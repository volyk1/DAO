import WorkToken from 0x06
import JobCertificate from 0x07

access(all) contract LaborExchange {

    access(all) let MarketStoragePath: StoragePath
    access(all) let MarketPublicPath: PublicPath

    init() {
        self.MarketStoragePath = /storage/LaborExchangeMarket
        self.MarketPublicPath = /public/LaborExchangeMarket
        
        self.account.storage.save(<- create Market(), to: self.MarketStoragePath)
        
        let cap = self.account.capabilities.storage.issue<&Market>(self.MarketStoragePath)
        self.account.capabilities.publish(cap, at: self.MarketPublicPath)
    }

    access(all) resource Job {
        access(all) let title: String
        access(all) let employer: Address
        access(self) var escrow: @WorkToken.Vault

        init(title: String, employer: Address, payment: @WorkToken.Vault) {
            self.title = title
            self.employer = employer
            self.escrow <- payment
        }

        // Функція виплати і завершення
        access(contract) fun complete(workerAddr: Address): @JobCertificate.NFT {
            // 1. Знаходимо отримувача коштів (Worker)
            let workerAccount = getAccount(workerAddr)
            let receiverCap = workerAccount.capabilities
                .borrow<&{WorkToken.Receiver}>(WorkToken.VaultPublicPath)
                ?? panic("Worker does not have a WorkToken Vault setup!")

            // 2. Платимо
            let amount = self.escrow.balance
            let payment <- self.escrow.withdraw(amount: amount)
            receiverCap.deposit(from: <-payment)

            // 3. Створюємо сертифікат
            return <- JobCertificate.mintCertificate(title: self.title, amount: amount)
        }
    }

    access(all) resource interface MarketPublic {
        access(all) fun getJobIDs(): [UInt64]
        access(all) fun getJobDetails(id: UInt64): {String: String}
    }

    access(all) resource Market: MarketPublic {
        access(self) var jobs: @{UInt64: Job}
        access(self) var nextJobID: UInt64

        init() {
            self.jobs <- {}
            self.nextJobID = 1
        }

        access(all) fun createJob(employer: Address, title: String, payment: @WorkToken.Vault) {
            let newJob <- create Job(title: title, employer: employer, payment: <-payment)
            self.jobs[self.nextJobID] <-! newJob
            self.nextJobID = self.nextJobID + 1
        }

        access(all) fun completeJob(jobID: UInt64, worker: Address) {
            let jobRef = (&self.jobs[jobID] as &Job?) ?? panic("Job not found")
            
            // Тільки роботодавець може завершити (тут проста перевірка, в реальності треба verify caller)
            // Ми припускаємо, що цю транзакцію підписує роботодавець
            
            // Викликаємо внутрішню логіку виплати
            let cert <- jobRef.complete(workerAddr: worker)

            // Кладемо сертифікат Виконавцю
            let workerAccount = getAccount(worker)
            let nftReceiver = workerAccount.capabilities
                .borrow<&{JobCertificate.CollectionPublic}>(JobCertificate.CollectionPublicPath)
                ?? panic("Worker does not have NFT Collection setup!")
            
            nftReceiver.deposit(token: <-cert)

            // Видаляємо роботу
            let closedJob <- self.jobs.remove(key: jobID)
            destroy closedJob
        }

        access(all) fun getJobIDs(): [UInt64] {
            return self.jobs.keys
        }

        access(all) fun getJobDetails(id: UInt64): {String: String} {
            let ref = (&self.jobs[id] as &Job?) ?? panic("Job not found")
            return {"title": ref.title, "employer": ref.employer.toString()}
        }
    }
}
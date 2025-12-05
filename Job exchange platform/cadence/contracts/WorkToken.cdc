access(all) contract WorkToken {

    access(all) var totalSupply: UFix64
    access(all) let VaultStoragePath: StoragePath
    access(all) let VaultPublicPath: PublicPath
    access(all) let MinterStoragePath: StoragePath

    init() {
        self.totalSupply = 0.0
        self.VaultStoragePath = /storage/workTokenVault
        self.VaultPublicPath = /public/workTokenReceiver // Для отримання
        self.MinterStoragePath = /storage/workTokenMinter

        // Адмін отримує мінтер
        self.account.storage.save(<-create Minter(), to: self.MinterStoragePath)
    }

    // Інтерфейс для отримання грошей
    access(all) resource interface Receiver {
        access(all) fun deposit(from: @Vault)
        access(all) var balance: UFix64
    }

    access(all) resource Vault: Receiver {
        access(all) var balance: UFix64

        init(balance: UFix64) {
            self.balance = balance
        }

        access(all) fun withdraw(amount: UFix64): @Vault {
            self.balance = self.balance - amount
            return <-create Vault(balance: amount)
        }

        access(all) fun deposit(from: @Vault) {
            // Ми просто додаємо баланс вхідного сейфу до нашого
            self.balance = self.balance + from.balance
            
            // І знищуємо порожній сейф, який нам передали
            destroy from
        }
    }

    access(all) fun createEmptyVault(): @Vault {
        return <-create Vault(balance: 0.0)
    }

    access(all) resource Minter {
        access(all) fun mintTokens(amount: UFix64): @Vault {
            WorkToken.totalSupply = WorkToken.totalSupply + amount
            return <-create Vault(balance: amount)
        }
    }
}
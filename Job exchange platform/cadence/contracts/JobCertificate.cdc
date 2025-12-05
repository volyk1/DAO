access(all) contract JobCertificate {

    access(all) var nextID: UInt64
    access(all) let CollectionStoragePath: StoragePath
    access(all) let CollectionPublicPath: PublicPath

    init() {
        self.nextID = 1
        self.CollectionStoragePath = /storage/JobCertificateCollection
        self.CollectionPublicPath = /public/JobCertificateCollection
    }

    access(all) resource NFT {
        access(all) let id: UInt64
        access(all) let jobTitle: String
        access(all) let paymentAmount: UFix64

        init(id: UInt64, title: String, amount: UFix64) {
            self.id = id
            self.jobTitle = title
            self.paymentAmount = amount
        }
    }

    access(all) resource interface CollectionPublic {
        access(all) fun getIDs(): [UInt64]
        access(all) fun deposit(token: @NFT)
        access(all) fun borrowNFT(id: UInt64): &NFT?
    }

    access(all) resource Collection: CollectionPublic {
        access(all) var ownedNFTs: @{UInt64: NFT}

        init() {
            self.ownedNFTs <- {}
        }

        access(all) fun deposit(token: @NFT) {
            self.ownedNFTs[token.id] <-! token
        }

        access(all) fun withdraw(withdrawID: UInt64): @NFT {
            let token <- self.ownedNFTs.remove(key: withdrawID) ?? panic("NFT not found")
            return <-token
        }

        access(all) fun getIDs(): [UInt64] {
            return self.ownedNFTs.keys
        }

        access(all) fun borrowNFT(id: UInt64): &NFT? {
            // Просто повертаємо посилання, воно автоматично буде опціональним (&NFT?)
            return &self.ownedNFTs[id]
        }
    }

    access(all) fun createEmptyCollection(): @Collection {
        return <-create Collection()
    }

    // Мінтер для Біржі
    access(all) fun mintCertificate(title: String, amount: UFix64): @NFT {
        let newNFT <- create NFT(id: self.nextID, title: title, amount: amount)
        self.nextID = self.nextID + 1
        return <- newNFT
    }
}
import WorkToken from 0x06
import JobCertificate from 0x07

transaction {
    prepare(acct: auth(Storage, Capabilities) &Account) {
        
        // 1. Налаштування Vault для токенів
        if acct.storage.borrow<&WorkToken.Vault>(from: WorkToken.VaultStoragePath) == nil {
            acct.storage.save(<-WorkToken.createEmptyVault(), to: WorkToken.VaultStoragePath)
            
            let cap = acct.capabilities.storage.issue<&{WorkToken.Receiver}>(WorkToken.VaultStoragePath)
            acct.capabilities.publish(cap, at: WorkToken.VaultPublicPath)
            log("Vault Setup Done")
        }

        // 2. Налаштування Колекції для NFT
        if acct.storage.borrow<&JobCertificate.Collection>(from: JobCertificate.CollectionStoragePath) == nil {
            acct.storage.save(<-JobCertificate.createEmptyCollection(), to: JobCertificate.CollectionStoragePath)

            let cap = acct.capabilities.storage.issue<&{JobCertificate.CollectionPublic}>(JobCertificate.CollectionStoragePath)
            acct.capabilities.publish(cap, at: JobCertificate.CollectionPublicPath)
            log("NFT Collection Setup Done")
        }
    }
}
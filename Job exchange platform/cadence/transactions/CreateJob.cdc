import WorkToken from 0x06
import LaborExchange from 0x08

transaction(title: String, budget: UFix64) {
    prepare(employer: auth(Storage) &Account) {
        
        // 1. Беремо гроші з гаманця роботодавця
        let vaultRef = employer.storage.borrow<&WorkToken.Vault>(from: WorkToken.VaultStoragePath)
            ?? panic("No money vault found")
        
        let payment <- vaultRef.withdraw(amount: budget)

        // 2. Знаходимо біржу
        let exchange = getAccount(0x08).capabilities
            .borrow<&LaborExchange.Market>(LaborExchange.MarketPublicPath)
            ?? panic("Exchange not found")

        // 3. Створюємо роботу
        exchange.createJob(employer: employer.address, title: title, payment: <-payment)
        log("Job Created: ".concat(title))
    }
}
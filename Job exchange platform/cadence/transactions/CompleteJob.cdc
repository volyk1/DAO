import LaborExchange from 0x08

transaction(jobID: UInt64, worker: Address) {
    prepare(employer: auth(Capabilities) &Account) {
        
        // Беремо посилання на біржу
        let exchange = getAccount(0x08).capabilities
            .borrow<&LaborExchange.Market>(LaborExchange.MarketPublicPath)
            ?? panic("Exchange not found")

        // Викликаємо завершення
        exchange.completeJob(jobID: jobID, worker: worker)
        
        log("Job Completed. Money sent to worker, NFT minted.")
    }
}
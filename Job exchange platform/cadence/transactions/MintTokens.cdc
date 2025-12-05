import WorkToken from 0x06

transaction(recipient: Address, amount: UFix64) {
    prepare(admin: auth(Storage) &Account) {
        let minter = admin.storage.borrow<&WorkToken.Minter>(from: WorkToken.MinterStoragePath)
            ?? panic("Only admin can mint")

        let newVault <- minter.mintTokens(amount: amount)

        let receiver = getAccount(recipient).capabilities
            .borrow<&{WorkToken.Receiver}>(WorkToken.VaultPublicPath)
            ?? panic("Recipient vault not found")

        receiver.deposit(from: <-newVault)
        log("Tokens Minted to ".concat(recipient.toString()))
    }
}
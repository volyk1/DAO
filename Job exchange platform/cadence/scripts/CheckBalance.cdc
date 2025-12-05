import WorkToken from 0x06

access(all) fun main(address: Address): UFix64 {
    let cap = getAccount(address).capabilities
        .borrow<&{WorkToken.Receiver}>(WorkToken.VaultPublicPath)
        ?? panic("No vault")
    
    return cap.balance
}
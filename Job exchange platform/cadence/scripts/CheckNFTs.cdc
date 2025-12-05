import JobCertificate from 0x07

access(all) fun main(address: Address): [String] {
    let cap = getAccount(address).capabilities
        .borrow<&{JobCertificate.CollectionPublic}>(JobCertificate.CollectionPublicPath)
        ?? panic("No collection")

    let ids = cap.getIDs()
    let titles: [String] = []

    for id in ids {
        let nft = cap.borrowNFT(id: id)!
        titles.append(nft.jobTitle.concat(" (ID: ").concat(id.toString()).concat(")"))
    }
    return titles
}
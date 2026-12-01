# Three Cs in blockchain systems - Communication, Consensus and Consistency
Dr. Muoi Tran
## Node components
- identity - like IP address in BitCoin and/or public keys (Ethereum)
- database of other peers' identities
- peering mechanism
## Zooming out
- public and private nodes
- public nodes accept inbound connections while private ones don't
- permissionless blockchains (like Bitcoin) have very high churn rate
	- nodes frequently join and leave blockchain network
## Disseminating information in network
- 3 main information types:
	- transactions - not yet verified
	- blocks - verified transactions
	- peer information
- information propagated via gossip protocol
	- gossip protocol in summary - you hear new information and propagate it around
	- detailed implementations vary in major way
## Consensus protocols
- proof of work
- proof of stake (bidding)

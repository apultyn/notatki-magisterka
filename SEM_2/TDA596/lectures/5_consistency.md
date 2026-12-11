# Consistency and replication
## Replication foundations
- replication - maintaining copies of data
- 4 goals:
	- **performance** - nearby copy shortens the request path
	- **scalability** - spreading reads and network traffic across multiple servers
	- **availability and reliability** - if original is unavailable, traffic can be redirected to copy
	- **fault tolerance** - some protocol can use agreement among healthy replicas to mask faulty results
- **consistency model** - contract specifying which read and write results are legal
- **data-centric model** - constraints histories across processes and replicas
- **replica management** - determines which servers host a copy and when
- **consistency protocol** - enforcing the chosen contract
## Data-centric consistency
- **history** - records operations, their processes and values read:
	- $W_i(x, a)$ - write operation, store value $a$ at item $x$ by process $i$
	- $R_i(x, b)$- read operation, returns value $b$ to process $i$
- message delivery and data-store order:
	- total message order - all receivers must receive messages in the same order, may not be in the order they were sent
	- per-sender FIFO - messages sent by the same sender must be delivered in the same order as they've been sent
	- causal message order - deliver each dependency before delivering a dependent message
- **sequential consistency** - one comming serial ordering to differentiate two valid executions:
	- two processes write the data to the same place
	- depending on when two readers read, you can get different results
	- ![[Pasted image 20261206173012.png]]
- **linearizability** - requires each operation to appear to take effect at one point between it's invocation and it's response
	- operations can be presented in a sequence that produces the proper output
- **causal consistency** - requires every process to observe potentially causally related writes in the same order
- **transaction** - groups operations into a logical unit
- **entry consistency** - using a lock synchronizes the state before the process enters and prohibits everybody else from accessing the same space
## Eventual and continuous consistency
### Eventual consistency
- **eventually consistent** - replicas converge to the same state when updates stop and they can propagate
	- reader can read different data at other replica
	- approach fitting read-heavy workloads such as cached webpages, or DNS name mappings
- **strong eventual consistency** - replicas that have incorporated the same updates should reach equivalent states even if updates arrived in different order
	- it needs deterministic conflict rule
### Continuous consistency
- **continuous consistency** - puts bounds on how far the replicas can diverge
- **consistency unit/conit** - chosen unit of consistency measurement
	- numerical deviation - at replica A, how many updates at other replicas are not seen by A
	- order deviation - for replica A, how many local updates are not propagated to other replicas
	- staleness deviation - for replica A, how long has it been since updates were propagated
## Client-centric consistency
- **session guarantee** - specification, which dependencies are preserved for a client
	- to exclude the possibility of client making changes, connecting to different replica and him not seing his own changes
- **four guarantees by dependency**
	- monotonic reads - read then read - next read includes writes relevant to earlier read
	- monotonic writes - write then write - client's prior writes to the item are applied in order before it's next write
	- read your writes - write then read - read includes the effect of the client's prior writes
	- write follow reads - read then write - new write is based on the version the client read
- recognizing failures:
## Replica management
- **Greedy placement**
	- start with sites empty and best known cost for each group to infinity
	- in each round evaluate the combined cost of S plus each unused site
	- add the site minimising the new total and update each group's best cost
	- problem - earlier selections remain fixed so solution may not be optimal
- initiator of a replica
	- permanent - data store's standing set of copies, slow changes of deployment
	- server-initiated - origin directs secondary servers to hold selected objects
	- client-initiated - client or proxy caches data
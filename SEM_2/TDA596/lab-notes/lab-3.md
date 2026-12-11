# Lab 3

### Stabilization
- periodically, the chord should ballance itself with `stabilize`, `fix fingers` and `check predecessor` 
	- who is responsible for that? seperate process? node? all nodes?
		- every node `n` calls `stabilize` to learn about newly joined nodes
			- it asks it's successor for the successors predecesor `p` and decides if `p` should be the successor of `n`
			- it also notifies the successor of `n` about itself and allows him to decide if `n` should be the new predecessor of that successor
		- every node `n` calls `fix-fingers`
		- every node `n` calls `check-predecessor`
### Node joining
- create new chord
- join chord
	- we know some node $n'$
	- we call `n.join(n')`
	- we need to find node $n_s$ that should be the successor of new node (it probably won't be the $n'$)
	- $n_s$ is notified by
### `find`
- used to find successor for newly joined node
- we are checking `pending` from last to first 
- `visited` prevents from checking the same node twice
- `owner` says if node is fit to return
- we check the next successor
	- if he holds the range of the seeked id, it is put at the top of the stack with flag `owner = true`, his successors are put next with the same flag, if the desired node fails or is inaccessible, the first successor is returned
	- `clockwisePeers` sorts the nodes in order in which they can be reached on chord
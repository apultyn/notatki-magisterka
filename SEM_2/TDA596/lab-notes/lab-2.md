# Lab 2
## Coordinator
- has `JobState` saved to `mr-checkpoint.json `with `ID` (identifier of a job), list of input files and lists of map and reduce task states
- each task state has attempt count, deadline from which coordinator can assign another attempt and done flag
- new coordinator picks up on previous task if it was run with:
	- same working directory
	- same input files in the same order
	- same amount of reducers
	- same socket name
## Worker
- worker first asks with empty job ID, after first successful response from coordinator it remembers it and attaches it to further requests
- that's how workers can survive coordinator failure
- after successful write to all partitions for map phase, worker creates empty `mr-attempt-jobID-tasktype-taskID-attempt.done` file 
	- that file is checked by the coordinator to accept the map phase
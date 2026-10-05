## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 6.0 — Process Management Utility

## Objective

This assignment demonstrates Linux process management through two Bash utilities and practical process-behaviour experiments.

The completed solution contains:

1. **`otProcessManager`** — performs Linux process-management operations.
2. **`ProcessManager.sh`** — registers and manages custom background services.
3. **Part C demonstrations** — shows the behaviour of running processes when their log files are cleared or deleted and when process priority is changed.

> **Documentation note:** This assignment was completed previously. The commands below document the completed implementation, while the screenshots are execution evidence from that completed work. The assignment is not recreated merely for documentation.

---

## Project Structure

```text
assignment6.0/
├── README.md
├── otProcessManager
├── ProcessManager.sh
├── sampleService.sh
├── services.db
├── logs/
│   └── process_manager.log
├── screenshots/
│   ├── part-a-step-01-process-operations.png
│   ├── part-a-step-02-process-state-and-kill.png
│   ├── part-b-step-01-process-manager.png
│   ├── part-c-step-01-log-process-behavior.png
│   └── final-01-git-verification.png
└── ...
```

---

# Part A — Process Management Utility

## Utility: `otProcessManager`

The `otProcessManager` utility provides the required process-management operations:

- Display Top N processes by memory usage
- Display Top N processes by CPU usage
- Kill the process having the least priority
- Display running duration using a process name or PID
- List orphan processes
- List zombie processes
- Kill a process using a process name or PID
- List processes waiting for resources

---

## A1. Top N Processes by Memory and CPU

### What this does

The `topProcess` operation displays the requested number of processes according to memory or CPU usage.

### Commands used

Top 5 processes by memory:

```bash
./otProcessManager topProcess 5 memory
```

Top 10 processes by CPU:

```bash
./otProcessManager topProcess 10 cpu
```

The completed implementation was also exercised with the CPU operation using the available process list.

### Verification

The existing execution evidence shows the utility returning process information for both memory and CPU-based sorting.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-01-process-operations.png`

![Assignment 6 — Top Process and Running Duration Verification](screenshots/part-a-step-01-process-operations.png)

### Result

The utility successfully retrieves and displays the requested top processes according to memory and CPU usage.

---

## A2. Running Duration by Process Name or PID

### What this does

The `RunningDurationProcess` operation determines how long a process has been running. It accepts either a process name or process ID.

### Commands used

Using a process name:

```bash
./otProcessManager RunningDurationProcess chrome
```

Using a PID:

```bash
./otProcessManager RunningDurationProcess 1234
```

The completed execution also demonstrated the operation with existing process names and PIDs.

### Verification

The execution evidence shows running-duration information being returned for the requested process.

### 📸 Verification Screenshot

The running-duration evidence is included in:

**Image path:** `screenshots/part-a-step-01-process-operations.png`

![Assignment 6 — Running Duration Verification](screenshots/part-a-step-01-process-operations.png)

### Result

The utility successfully accepts both process names and PIDs for running-duration lookup.

---

## A3. Kill Process Having Least Priority

### What this does

The `killLeastPriorityProcess` operation identifies the process with the lowest priority and terminates it.

### Command used during implementation

```bash
./otProcessManager killLeastPriorityProcess
```

### Verification

The completed execution evidence demonstrates the least-priority process selection and kill operation.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-02-process-state-and-kill.png`

![Assignment 6 — Least Priority Process Verification](screenshots/part-a-step-02-process-state-and-kill.png)

### Result

The least-priority process operation was implemented and exercised successfully.

---

## A4. List Orphan and Zombie Processes

### What this does

These operations inspect the process table for orphan and zombie processes.

### Commands used

Orphan processes:

```bash
./otProcessManager listOrphanProcess
```

Zombie processes:

```bash
./otProcessManager listZoombieProcess
```

### Verification

The completed execution evidence shows the output of both process-state checks.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-02-process-state-and-kill.png`

![Assignment 6 — Orphan and Zombie Verification](screenshots/part-a-step-02-process-state-and-kill.png)

### Result

The utility successfully provides orphan-process and zombie-process listings.

---

## A5. Kill Process by Name or PID

### What this does

The `killProcess` operation terminates a selected process using either its PID or process name.

### Commands used during implementation

Using a PID:

```bash
./otProcessManager killProcess 1234
```

Using a process name:

```bash
./otProcessManager killProcess chrome
```

### Verification

The completed execution evidence contains the process-kill operation and its resulting process state.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-02-process-state-and-kill.png`

![Assignment 6 — Kill Process Verification](screenshots/part-a-step-02-process-state-and-kill.png)

### Result

The utility supports process termination using both PID and process name.

---

## A6. List Processes Waiting for Resources

### What this does

The `ListWaitingProcess` operation lists processes that are in a waiting state.

### Command used

```bash
./otProcessManager ListWaitingProcess
```

### Verification

The completed execution evidence shows the waiting-process operation.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-02-process-state-and-kill.png`

![Assignment 6 — Waiting Process Verification](screenshots/part-a-step-02-process-state-and-kill.png)

### Result

The utility successfully performs the waiting-process inspection.

---

# Part B — Process Manager Utility

## Utility: `ProcessManager.sh`

The `ProcessManager.sh` utility manages user-defined background services.

A service is registered with:

- a script path
- an alias
- a stored PID after startup

The implementation stores service information in `services.db`.

---

## B1. Register a Service

### What this does

Registers a service script under an alias so it can subsequently be managed by the utility.

### Command used

```bash
./ProcessManager.sh -o register -s /path/to/script.sh -a service1
```

### Implementation detail

The completed project uses `sampleService.sh` as the continuously running sample service.

### Verification

The existing Part B execution evidence shows service registration and the registered service information.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Process Manager Verification](screenshots/part-b-step-01-process-manager.png)

### Result

The service-registration operation was successfully implemented and exercised.

---

## B2. Start a Service

### What this does

Starts a registered service as a background process.

### Command used

```bash
./ProcessManager.sh -o start -a service1
```

### Implementation detail

The completed utility starts the script in the background using `nohup` and stores the resulting PID.

### Verification

The Part B execution evidence shows the service being started and its process information being returned.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Service Start Verification](screenshots/part-b-step-01-process-manager.png)

### Result

The registered service can be started as a background process.

---

## B3. Check Service Status

### What this does

Displays whether a particular registered service is currently running.

### Command used

```bash
./ProcessManager.sh -o status -a service1
```

### Verification

The completed execution evidence shows the service status operation.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Service Status Verification](screenshots/part-b-step-01-process-manager.png)

### Result

The utility successfully reports the status of a registered service.

---

## B4. Stop a Service

### What this does

Terminates a service managed by `ProcessManager.sh`.

### Command used

```bash
./ProcessManager.sh -o kill -a service1
```

### Verification

The completed Part B evidence includes the service kill/stop operation.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Service Stop Verification](screenshots/part-b-step-01-process-manager.png)

### Result

A registered service can be stopped through the process manager.

---

## B5. Change Service Priority

### What this does

Changes the scheduling priority of a managed service.

### Command used

```bash
./ProcessManager.sh -o priority -p low -a service1
```

Supported priority values are:

```text
high
med
low
```

The implementation uses Linux `renice` to change process priority.

### Verification

The Part B execution evidence shows the priority operation and the resulting process details.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Service Priority Verification](screenshots/part-b-step-01-process-manager.png)

### Result

The process manager successfully changes the priority of a registered service.

---

## B6. List Registered Services

### What this does

Displays the aliases of services registered with the process manager.

### Command used

```bash
./ProcessManager.sh -o list
```

### Verification

The completed execution evidence shows the registered services.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Service List Verification](screenshots/part-b-step-01-process-manager.png)

### Result

Registered services can be listed through the utility.

---

## B7. Display Service Details

### What this does

Displays process details for services managed by the utility.

### Command used

```bash
./ProcessManager.sh -o top
```

### Output format

```text
Alias           PID      State      Priority      Script
service1        40685    SN         10            sampleService.sh
```

### Verification

The completed Part B screenshot shows service details including alias, PID, state, priority, and script.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-process-manager.png`

![Assignment 6 — Service Details Verification](screenshots/part-b-step-01-process-manager.png)

### Result

The utility successfully displays details of services started through the process manager.

---

# Part C — Process Behaviour Demonstration

Part C demonstrates how a running process behaves when its log file is cleared or deleted and when its priority is changed.

---

## C1. Clear the Log File of a Running Process

### What this does

Clears the current contents of the process log without stopping the running process.

### Command used

```bash
> logs/process_manager.log
```

### Verification

The completed execution demonstrated that:

- the existing log contents were removed
- the running service continued executing
- new log entries were written afterward

### 📸 Verification Screenshot

**Image path:** `screenshots/part-c-step-01-log-process-behavior.png`

![Assignment 6 — Clear Log Behaviour](screenshots/part-c-step-01-log-process-behavior.png)

### Result

Clearing the log file does not stop the running process.

---

## C2. Delete the Log File of a Running Process

### What this does

Deletes the log file while the service process continues running.

### Command used

```bash
rm logs/process_manager.log
```

### Verification

The completed execution demonstrated that the process continued running and the log file was recreated because the service continuously writes using append (`>>`).

### 📸 Verification Screenshot

**Image path:** `screenshots/part-c-step-01-log-process-behavior.png`

![Assignment 6 — Deleted Log Behaviour](screenshots/part-c-step-01-log-process-behavior.png)

### Result

Deleting the log file does not terminate the running service. The log is recreated when the running process writes to it again.

---

## C3. Change Process Priority

### What this does

Changes the priority of a running service and verifies the resulting process information.

### Command used

```bash
./ProcessManager.sh -o priority -p low -a service1
```

### Verification

The priority was verified using:

```bash
./ProcessManager.sh -o top
```

The completed evidence shows the resulting service/process details.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-c-step-01-log-process-behavior.png`

![Assignment 6 — Process Priority Behaviour](screenshots/part-c-step-01-log-process-behavior.png)

### Result

The running process priority can be modified and observed through the process manager.

---

# Implementation Details

## `otProcessManager`

The utility uses standard Linux process-management commands including:

```text
ps
awk
grep
head
kill
pkill
```

These commands are combined to retrieve process information, filter required data, identify target processes, and perform process-management operations.

---

## `ProcessManager.sh`

Registered services are stored in:

```text
services.db
```

The service information follows the structure:

```text
Alias : ScriptPath : PID
```

When a service is started:

- the script executes in the background using `nohup`
- the resulting PID is stored
- status is checked using `ps`
- process priority is changed using `renice`

---

## `sampleService.sh`

The sample service runs continuously and writes the current timestamp to:

```text
logs/process_manager.log
```

The service writes periodically, making it suitable for demonstrating:

- service registration
- service startup
- process status
- log clearing
- log deletion and recreation
- process priority changes

---

# Linux Commands Used

The completed implementation uses commands including:

```text
ps
grep
awk
head
cut
kill
pkill
renice
nohup
chmod
sleep
truncate
rm
```

---

# Final Verification

The final repository verification will confirm:

- Assignment 6 scripts are present
- the reviewer-ready `README.md` is present
- all evidence screenshots are present
- screenshot references use relative paths
- no unrelated work is staged

### 📸 Final Verification Screenshot

**Image path:** `screenshots/final-01-git-verification.png`

![Assignment 6 — Final Git Verification](screenshots/final-01-git-verification.png)

---

# Assignment 6 Result

All three parts of the assignment were completed:

### Part A

- [x] Top N processes by memory
- [x] Top N processes by CPU
- [x] Kill least-priority process
- [x] Running duration by process name/PID
- [x] List orphan processes
- [x] List zombie processes
- [x] Kill process by name/PID
- [x] List waiting processes

### Part B

- [x] Register service
- [x] Start service
- [x] Check service status
- [x] Stop service
- [x] Change service priority
- [x] List registered services
- [x] Display service details

### Part C

- [x] Clear log of running process
- [x] Delete log of running process
- [x] Observe continued process/log behaviour
- [x] Change process priority

**Assignment 6.0 — Completed Successfully.** ✅


# C-Route: C++ Service Discovery and Load Balancing System

C-Route is a distributed system for service discovery, routing, and load balancing. It is primarily built in C++ and Go. It allows client applications to discover backend services using logical Module IDs (ModID) and Command IDs (CmdID), abstracting physical IP/port locations. It provides client-side load balancing based on real-time host health and automatic route updates.

## System Architecture

The system comprises six components:

  * **Network Reactor (`croute_reactor`):** A foundational C++ library providing a non-blocking, event-driven network framework based on the Reactor pattern (using `epoll`). It includes a thread pool (`thread_pool`)  for executing business logic separately from I/O threads.
  * **DNS Service (`croute_dns`):** The central route management service. It reads routing information from a MySQL database (`RouteData` table). It monitors the database for route changes (via `RouteVersion` and `RouteChange` tables)  and pushes updates to subscribed Load Balancing Agents.
  * **Load Balancing Agent (`croute_lb_agent`):** A client-side daemon that subscribes to the DNS Service to maintain a local route cache. It runs high-performance UDP servers  to respond to host lookup requests from the local Client API.
  * **Reporter Service (`croute_reporter`):** A collector service that receives host status reports (e.g., success, error, overload) from all Load Balancing Agents via TCP. It uses a dedicated thread pool to batch-write these statistics to the MySQL `ServerCallStatus` table.
  * **Client API (`croute_api`):** A C++ client library (`libcrouteclient.a`) that applications link against. It provides APIs (`get_host`, `get_route`, `report`)  that communicate with the local `croute_lb_agent` over a low-latency UDP protocol.
  * **Web Dashboard (`croute_web`):** A Go (Beego framework) application  that provides a UI for managing the system. It interacts directly with the MySQL database to view host status (`ServerCallStatus`)  and manage the route map (`RouteData` table).

## Technical Highlights and Design Principles

This system implements design patterns for high-performance, resilient distributed systems.

### 1 High-Performance Network Reactor (croute_reactor)

All C++ services are built on a custom network library based on the Reactor pattern.

  * **Non-Blocking I/O:** Uses Linux `epoll` for efficient I/O multiplexing to handle a large number of concurrent connections.
  * **I/O and Logic Separation:** The main thread (Reactor) handles I/O events. Business logic is handed off as tasks to a thread pool (`thread_pool`). This prevents business logic from blocking network I/O.
  * **Efficient Buffer Management:** A custom buffer pool (`buf_pool`)  pre-allocates and manages memory blocks of fixed sizes (e.g., 4K, 16K, 1M) in free lists. This avoids frequent `malloc`/`free` system calls and heap fragmentation.

### 2 Real-Time Route Discovery (Delta Push Model)

The system uses a publish/subscribe model for route updates.

  * **Centralized Truth:** MySQL serves as the single source of truth for routes (`RouteData` table). The `croute_web` dashboard updates this database.
  * **Version-Based Change Detection:** A `RouteVersion` table is used. When routes are modified (e.g., via `croute_web`), this table's version is incremented. The `RouteChange` table logs *which* ModID/CmdID pairs were affected.
  * **Efficient Delta Push:** The `croute_dns` service polls the `RouteVersion` table. If a new version is detected, it queries `RouteChange` to get the *delta* (only the services that changed)  and pushes only these specific updates to all subscribed `croute_lb_agent` instances.

### 3 Client-Side Dynamic Load Balancing (croute_lb_agent)

Load balancing logic is executed on the client-side agent, distributing computation and eliminating a central proxy bottleneck.

  * **Health-Aware Balancing:** The agent maintains two lists for each service (ModID/CmdID): `_idle_list` and `_overload_list`.
  * **Dynamic Overload Detection:** A host is moved from "idle" to "overload" if its recent error rate exceeds the `err_rate` threshold or it surpasses the `contin_err_limit`. This decision is based on *virtual* counters (`vsucc`, `verr`) reported by the API.
  * **Active Recovery Probing:** To ensure recovered hosts re-enter the pool, the agent periodically (every `probe_num` requests ) sends one request to a host from the `_overload_list`.
  * **Sliding Window Statistics:** All health counters (`vsucc`, `verr`) are reset after a timeout (`idle_timeout`, `overload_timeout`). This ensures balancing decisions are based on *recent* health, allowing hosts to recover from transient failures.

### 4 High-Performance API (croute_api)

The API for communication between an application and its local agent is optimized for low latency.

  * **UDP Protocol:** The API uses UDP  for `get_host` and `report` requests. This avoids TCP connection setup/teardown overhead.
  * **Request/Response Matching:** A sequence number (`seq`) is used in `GetHostRequest`  and `GetHostResponse`  to match requests with responses over the connectionless UDP protocol.

### 5 Decoupled Statistics Reporting (croute_reporter)

The system separates real-time load balancing decisions from long-term statistics collection.

  * **Dual Counters:** The `host_info` struct  maintains two sets of counters: virtual (`vsucc`, `verr`) for real-time balancing, and real (`rsucc`, `rerr`) for reporting.
  * **Asynchronous Batching:** The load balancing logic uses the virtual counters. The "real" counters are aggregated and sent asynchronously by `croute_lb_agent` to the `croute_reporter` service.
  * **Resilience:** This decoupling ensures that a slow database or a failure in the `croute_reporter` service  does not impact the real-time service discovery and load balancing capabilities of the `croute_lb_agent`.

## How to Build

The project uses Makefiles for its C++ components and standard Go build tools.

### 1 Build Protocol Buffers

The `croute.proto` file  defines all C++ service communication. It must be compiled first.

```bash
cd base/proto
./build.sh
```

### 2 Build All C++ Services & API

Run the top-level Makefile to build all C++ binaries and the client library.

```bash
make
```

This compiles: `croute_reactor`, `croute_dns`, `croute_reporter`, `croute_lb_agent`, `croute_api`, and `example` clients. Binaries are placed in their respective `bin/` directories.

### 3 Build Web Dashboard

(Requires Go and Beego environment setup)

```bash
cd croute_web
go build
```

## How to Run

### 1 Database Setup

The system requires a MySQL database. Run the following SQL script to create the necessary schema and tables.

```bash
# mysql -u YOUR_USER -p < base/sql/croute_dns.sql
```

(Optional) Populate with sample route data:

```bash
# mysql -u YOUR_USER -p < base/sql/croute_dns_insert.sql
```

### 2 Configure Services

Edit the `.ini` configuration files in each component's `conf/` directory to match your MySQL credentials and desired ports:

  * `croute_dns/conf/croute_dns.ini` 
  * `croute_lb_agent/conf/lb_agent.ini` 
  * `croute_reporter/conf/croute_reporter.ini` 

### 3 Run Services (in order)

A helper script `run_croute` is provided.

```bash
# 1. Start the reporter service
./run_croute reporter

# 2. Start the DNS service
./run_croute dns

# 3. Start the Load Balancing Agent
./run_croute lbagent

# 4. Start the Web Dashboard
./run_croute web
```

The web interface will be available at `http://127.0.0.1:8080`. You must "log in" by providing the MySQL database credentials on the web page.

## Client API & Examples

The `api/cpp/example/` directory provides examples of how a client application uses the `croute_api` library.

  * **Get a Single Host:** Requests one available, healthy host for a given ModID/CmdID.
    ```bash
    # ./run_croute test gethost 1 1
    ```
  * **Get All Hosts:** Requests all known hosts for a service, bypassing load balancing.
    ```bash
    # ./run_croute test getroute 1 2
    ```
  * **Simulator:** Simulates client traffic, including reporting successful and failed calls to test the agent's load balancing.
    ```bash
    # ./run_croute test simulator 1 1 2 1000
    ```
  * **QPS Test:** A multi-threaded performance test to measure the request-per-second throughput of the agent's `get_host` UDP server.
    ```bash
    # ./run_croute test qps 4
    ```
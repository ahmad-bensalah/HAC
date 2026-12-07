<p align="center">
  <img src="docs/assets/logo.svg" alt="Hadoop As Code (HAC) logo: three linked server nodes, one master in orange and two data nodes in blue" width="150">
</p>

<h1 align="center">Hadoop As Code (HAC)</h1>

<p align="center">
  A complete 3-node big-data cluster on Proxmox VE, built entirely as code.<br>
  <b>Terraform</b> creates the VMs, <b>Ansible</b> installs and runs
  HDFS, YARN, Hive, HBase HA, ZooKeeper, Kafka and JanusGraph.
</p>

<p align="center">
  <a href="https://github.com/ahmad-bensalah/HAC/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/ahmad-bensalah/HAC?label=release&color=2ea44f"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <img alt="Infrastructure as Code" src="https://img.shields.io/badge/IaC-Terraform%20%2B%20Ansible-5C4EE5">
</p>

<p align="center">
  <img alt="Proxmox VE 8" src="https://img.shields.io/badge/Proxmox%20VE-8-E57000?logo=proxmox&logoColor=white">
  <img alt="Terraform 1.5+" src="https://img.shields.io/badge/Terraform-1.5%2B-844FBA?logo=terraform&logoColor=white">
  <img alt="bpg/proxmox provider 0.125" src="https://img.shields.io/badge/bpg%2Fproxmox-0.125-7B42BC?logo=hashicorp&logoColor=white">
  <img alt="Ansible 2.14+" src="https://img.shields.io/badge/Ansible-2.14%2B-EE0000?logo=ansible&logoColor=white">
  <img alt="Ubuntu 22.04" src="https://img.shields.io/badge/Ubuntu-22.04-E95420?logo=ubuntu&logoColor=white">
</p>

<p align="center">
  <img alt="OpenJDK 8" src="https://img.shields.io/badge/OpenJDK-8-437291?logo=openjdk&logoColor=white">
  <img alt="Apache Hadoop 3.3.6" src="https://img.shields.io/badge/Hadoop-3.3.6-66CCFF?logo=apachehadoop&logoColor=black">
  <img alt="Apache Hive 3.1.3" src="https://img.shields.io/badge/Hive-3.1.3-FDEE21?logo=apachehive&logoColor=black">
  <img alt="MySQL 8.0" src="https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white">
  <img alt="Apache ZooKeeper 3.8.3" src="https://img.shields.io/badge/ZooKeeper-3.8.3-D22128?logo=apache&logoColor=white">
  <img alt="Apache HBase 2.5.12" src="https://img.shields.io/badge/HBase-2.5.12-BE160C?logo=apache&logoColor=white">
  <img alt="Apache Kafka 3.9.2" src="https://img.shields.io/badge/Kafka-3.9.2-231F20?logo=apachekafka&logoColor=white">
  <img alt="JanusGraph 1.0.1" src="https://img.shields.io/badge/JanusGraph-1.0.1-2F6F9F">
  <img alt="Jupyter Notebook" src="https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white">
  <img alt="Python 3.10" src="https://img.shields.io/badge/Python-3.10-3776AB?logo=python&logoColor=white">
</p>

<p align="center">
  <a href="#quick-start"><b>Quick start</b></a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#daily-use">Daily use</a> ·
  <a href="#labs">Labs</a> ·
  <a href="#manual-commands">Manual commands</a> ·
  <a href="#troubleshooting">Troubleshooting</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

<br>

**HAC** builds the whole cluster from code. One `terraform apply` creates three Ubuntu VMs on Proxmox. One `ansible-playbook site.yml`
turns them into a working cluster with high availability for HBase, a 3-node ZooKeeper quorum
and 3 Kafka brokers. After that, one playbook per lab starts or stops only the services that
lab needs. Every playbook is safe to run again.

```mermaid
flowchart LR
    A[terraform apply] -->|clones Ubuntu 22.04<br>cloud-init template| B[Proxmox VE<br>3 VMs]
    A -->|writes| C[ansible/<br>inventory.proxmox.ini]
    C --> D[ansible-playbook<br>site.yml]
    D -->|installs + configures| B
    B --> E[HDFS · YARN · Hive<br>HBase HA · ZooKeeper]
    B --> F[Kafka · Jupyter]
    B --> G[JanusGraph]
```

## Tech stack

| | Tool | Version | Role in the lab |
|:-:|---|---|---|
| <img src="https://img.shields.io/badge/-%20-E57000?logo=proxmox&logoColor=white" alt="Proxmox"> | Proxmox VE | 8 | Hypervisor that hosts the VMs |
| <img src="https://img.shields.io/badge/-%20-844FBA?logo=terraform&logoColor=white" alt="Terraform"> | Terraform + `bpg/proxmox` | ≥ 1.5 / 0.125 | Creates the VMs and the Ansible inventory |
| <img src="https://img.shields.io/badge/-%20-EE0000?logo=ansible&logoColor=white" alt="Ansible"> | Ansible | ≥ 2.14 | Installs, configures, starts and stops everything |
| <img src="https://img.shields.io/badge/-%20-E95420?logo=ubuntu&logoColor=white" alt="Ubuntu"> | Ubuntu Server | 22.04 | OS of the VMs (cloud image) |
| <img src="https://img.shields.io/badge/-%20-437291?logo=openjdk&logoColor=white" alt="OpenJDK"> | OpenJDK | 8 | Java runtime of all services |
| <img src="https://img.shields.io/badge/-%20-66CCFF?logo=apachehadoop&logoColor=black" alt="Hadoop"> | Apache Hadoop | 3.3.6 | HDFS storage, YARN, MapReduce |
| <img src="https://img.shields.io/badge/-%20-FDEE21?logo=apachehive&logoColor=black" alt="Hive"> | Apache Hive | 3.1.3 | SQL on HDFS (Metastore + HiveServer2) |
| <img src="https://img.shields.io/badge/-%20-4479A1?logo=mysql&logoColor=white" alt="MySQL"> | MySQL | 8.0 | Hive metastore database |
| <img src="https://img.shields.io/badge/-%20-D22128?logo=apache&logoColor=white" alt="ZooKeeper"> | Apache ZooKeeper | 3.8.3 | 3-node quorum for HBase HA and Kafka |
| <img src="https://img.shields.io/badge/-%20-BE160C?logo=apache&logoColor=white" alt="HBase"> | Apache HBase | 2.5.12 | NoSQL store, active + backup HMaster |
| <img src="https://img.shields.io/badge/-%20-231F20?logo=apachekafka&logoColor=white" alt="Kafka"> | Apache Kafka | 3.9.2 | 3 brokers (ZooKeeper mode), topic `INGTopic` |
| <img src="https://img.shields.io/badge/-%20-F37626?logo=jupyter&logoColor=white" alt="Jupyter"> | Jupyter Notebook | latest | Python producer / consumer for Kafka |
| <img src="https://img.shields.io/badge/-%20-2F6F9F" alt="JanusGraph"> | JanusGraph | 1.0.1 | Graph database stored in HBase |

All versions are set in [`ansible/group_vars/all.yml`](ansible/group_vars/all.yml).

## Quick start

> [!NOTE]
> You need a Proxmox VE 8 host with an Ubuntu 22.04 cloud-init template and an API token.
> If you don't have them yet, follow [Prepare Proxmox](#1-prepare-proxmox-once) first (5 minutes).

```bash
# 1. Get the code and the Ansible collections
git clone git@github.com:ahmad-bensalah/HAC.git
cd HAC
ansible-galaxy collection install -r ansible/requirements.yml

# 2. Configure (tfvars is git-ignored)
cp terraform/terraform.tfvars.example terraform/terraform.tfvars    # edit node, IPs, storage
export PROXMOX_VE_ENDPOINT="https://<proxmox-host>:8006/"
export PROXMOX_VE_API_TOKEN="terraform@pve!hadoop=<secret>"

# 3. Create the 3 VMs
terraform -chdir=terraform init
terraform -chdir=terraform apply

# 4. Install and start the cluster (20-40 min)
cd ansible
ansible all -m ping
ansible-playbook site.yml
```

Then open the HDFS UI at `http://<master-ip>:9870`.

## Architecture

```mermaid
flowchart TB
    subgraph M["master · 3 vCPU · 4 GB"]
        NN[NameNode] --- RM[ResourceManager]
        JHS[JobHistory] --- HMS[Hive Metastore + HiveServer2]
        MY[(MySQL)] --- HM[HMaster active]
        ZK1[ZooKeeper 1] --- K1[Kafka 1]
        JG[JanusGraph] --- JU[Jupyter]
    end
    subgraph D1["datanode1 · 2 vCPU · 3 GB"]
        DN1[DataNode] --- NM1[NodeManager]
        RS1[RegionServer] --- HMB[HMaster backup]
        ZK2[ZooKeeper 2] --- K2[Kafka 2]
    end
    subgraph D2["datanode2 · 2 vCPU · 3 GB"]
        DN2[DataNode] --- NM2[NodeManager]
        RS2[RegionServer] --- ZK3[ZooKeeper 3]
        K3[Kafka 3]
    end
    M <--> D1
    M <--> D2
    D1 <--> D2
```

| VM | Default IP | CPU | RAM | Disk | Services |
|---|---|:-:|:-:|:-:|---|
| `master` | 192.168.1.10 | 3 | 4 GB | 40 GB | NameNode, SecondaryNameNode, ResourceManager, JobHistory, MySQL, Hive Metastore, HiveServer2, HMaster (active), ZooKeeper, Kafka broker 1, Jupyter, JanusGraph |
| `datanode1` | 192.168.1.12 | 2 | 3 GB | 40 GB | DataNode, NodeManager, HRegionServer, HMaster (backup), ZooKeeper, Kafka broker 2 |
| `datanode2` | 192.168.1.13 | 2 | 3 GB | 40 GB | DataNode, NodeManager, HRegionServer, ZooKeeper, Kafka broker 3 |

- IPs, sizes and network come from `terraform/terraform.tfvars`.
- Keep the VM names `master`, `datanode1` and `datanode2`: the Ansible roles use them.
- All services run as the Linux user **`hadoop`**. Each product is installed in its home:
  `~/hadoop`, `~/hive`, `~/hbase`, `~/zookeeper`, `~/kafka` and `~/janusgraph`.
- Start order: **ZooKeeper → HDFS → YARN → Hive → HBase**. Stop in the reverse order.

## Installation

### 1. Prepare Proxmox (once)

Run these commands **on the Proxmox host** (web UI › node › Shell, or `ssh root@<proxmox>`).

<details open>
<summary><b>1.1 Create the Ubuntu 22.04 cloud-init template</b></summary>

Adapt `9000` (template id), `local-lvm` (storage) and `vmbr0` (bridge) to your setup.

```bash
cd /var/lib/vz/template/iso
wget https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img

qm create 9000 --name ubuntu-2204-template --memory 2048 --cores 2 \
  --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci
qm set 9000 --scsi0 local-lvm:0,import-from=/var/lib/vz/template/iso/jammy-server-cloudimg-amd64.img
qm set 9000 --ide2 local-lvm:cloudinit --boot order=scsi0 --serial0 socket --vga serial0
qm template 9000
```
</details>

<details open>
<summary><b>1.2 Create an API token for Terraform</b></summary>

```bash
pveum role add TerraformProv -privs "Datastore.AllocateSpace Datastore.Audit \
  Pool.Allocate Sys.Audit Sys.Console Sys.Modify SDN.Use \
  VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU \
  VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network \
  VM.Config.Options VM.Migrate VM.PowerMgmt"
pveum user add terraform@pve
pveum aclmod / -user terraform@pve -role TerraformProv
pveum user token add terraform@pve hadoop --privsep 0
```

The last command prints the secret **only once**. The full token is `terraform@pve!hadoop=<secret>`.
</details>

### 2. Prepare your workstation

| Need | Check | Install |
|---|---|---|
| Terraform ≥ 1.5 | `terraform version` | [developer.hashicorp.com/terraform/install](https://developer.hashicorp.com/terraform/install) |
| Ansible ≥ 2.14 | `ansible --version` | `pipx install ansible` |
| Ansible collections | `ansible-galaxy collection list` | `ansible-galaxy collection install -r ansible/requirements.yml` |
| SSH key pair | `ls ~/.ssh/id_ed25519.pub` | `ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""` |

Proxmox needs about **10 GB of free RAM, 7 vCPUs and 120 GB of disk**. The VMs need Internet
access, because they download about 2 GB of packages. Your workstation must reach their IPs
on port 22 and on the web UI ports.

### 3. Configure Terraform

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
export PROXMOX_VE_ENDPOINT="https://<proxmox-host>:8006/"
export PROXMOX_VE_API_TOKEN="terraform@pve!hadoop=<secret>"
```

<details>
<summary>All Terraform variables</summary>

| Variable | Default | Meaning |
|---|---|---|
| `proxmox_endpoint` | `$PROXMOX_VE_ENDPOINT` | Proxmox API URL |
| `proxmox_api_token` | `$PROXMOX_VE_API_TOKEN` | `user@realm!tokenid=secret` (sensitive) |
| `proxmox_insecure` | `false` | `true` for the default self-signed certificate |
| `proxmox_node` | – | Proxmox node name (e.g. `pve`) |
| `template_vm_id` | – | Id of the cloud-init template (e.g. `9000`) |
| `template_node` | same node | Node holding the template, if different |
| `datastore` | `local-lvm` | Storage for disks and the cloud-init drive |
| `disk_interface` | `scsi0` | Boot disk of the template (`scsi0` or `virtio0`) |
| `bridge` | `vmbr0` | Network bridge |
| `cpu_type` | `x86-64-v2-AES` | CPU type (`host` also works) |
| `qemu_agent` | `false` | `true` only if the template has `qemu-guest-agent` |
| `gateway` | – | Default gateway of the VMs |
| `cidr_prefix` | `24` | Network prefix length |
| `dns_servers` | `1.1.1.1, 8.8.8.8` | DNS servers |
| `vm_user` | `ubuntu` | User created by cloud-init, used by Ansible |
| `ssh_public_key_path` | `~/.ssh/id_ed25519.pub` | Key installed on the VMs |
| `ssh_private_key_path` | `~/.ssh/id_ed25519` | Key path written into the inventory |
| `nodes` | 3 VMs | `name => { role, ip, cpu, ram, disk, vm_id }` |
</details>

### 4. Create the VMs

```bash
cd terraform
terraform init      # download the provider; commit the .terraform.lock.hcl it creates
terraform plan      # shows the 3 VMs to create
terraform apply     # clones, resizes, sets IPs + SSH key, starts, writes the inventory
terraform output    # IPs, VM ids, web UI links
```

Wait about 1 minute for cloud-init, then check: `ssh ubuntu@<master-ip> hostname` should print `master`.

### 5. Install the cluster

```bash
cd ../ansible
ansible all -m ping          # 3 x "pong"
ansible-playbook site.yml    # about 20-40 min
```

`ansible.cfg` already points to `inventory.proxmox.ini`, so you don't need `-i`.

<details>
<summary>What <code>site.yml</code> does, step by step</summary>

| # | Role / play | Hosts | Action |
|:-:|---|---|---|
| 0 | wait | all | Waits for SSH and for cloud-init to finish |
| 1 | `common` | all | Java 8, `hadoop` user, `/etc/hosts` (kept after reboot), SSH key from master to every node |
| 2 | `hadoop` | all | Hadoop 3.3.6, `core/hdfs/yarn/mapred-site.xml`, `workers` |
| 3 | `format_master` | master | `hdfs namenode -format` (first run only) |
| 4 | `mysql` | master | MySQL, database `hivedb`, user `hive` |
| 5 | `hive` | master | Hive 3.1.3, JDBC driver, Guava fix, `hive-site.xml`, metastore schema |
| 6 | `zookeeper` | all | 3-node quorum (`myid` 1, 2, 3) |
| 7 | `hbase` | all | HBase 2.5.12 HA (`regionservers`, `backup-masters`) |
| 8 | `kafka` | all | Kafka 3.9.2 brokers (`broker.id` 1, 2, 3) |
| 9 | `jupyter` | master | Jupyter, `kafka-python`, `matplotlib`, the `INGTopic` notebook |
| 10 | `janusgraph` | master | JanusGraph 1.0.1 on HBase (not started) |
| 11 | `start_cluster.yml` | all | Starts ZooKeeper, HDFS, YARN, Hive and HBase, then prints `jps` |

At the end you should see:

```
master:    NameNode, SecondaryNameNode, ResourceManager, JobHistoryServer, RunJar x2 (Hive), HMaster, QuorumPeerMain
datanode1: DataNode, NodeManager, HRegionServer, HMaster (backup), QuorumPeerMain
datanode2: DataNode, NodeManager, HRegionServer, QuorumPeerMain
```
</details>

## Daily use

Run these from `ansible/`. All start playbooks are safe on a cluster that is already running.

| Goal | Command | Starts / stops |
|---|---|---|
| Start the main cluster | `ansible-playbook playbooks/start_cluster.yml` | ZooKeeper, HDFS, YARN, JobHistory, Hive, HBase HA |
| Stop everything | `ansible-playbook playbooks/stop_cluster.yml` | JanusGraph, Kafka, HBase, Hive, YARN, HDFS, ZooKeeper |
| Start the Kafka lab | `ansible-playbook playbooks/start_kafka.yml` | ZooKeeper, 3 brokers, topic `INGTopic` |
| Stop the Kafka lab | `ansible-playbook playbooks/stop_kafka.yml` | Kafka, then ZooKeeper |
| Start the JanusGraph lab | `ansible-playbook playbooks/start_janusgraph.yml` | ZooKeeper, HDFS, HBase HA, JanusGraph (8182) |
| Stop the JanusGraph lab | `ansible-playbook playbooks/stop_janusgraph.yml` | Same as `stop_cluster.yml` |

> [!IMPORTANT]
> Always run `stop_cluster.yml` before you shut down or reboot the VMs. HBase loses unflushed
> data if HDFS stops first. The services don't start on boot: after a reboot, run `start_cluster.yml`.

> [!TIP]
> Run one lab at a time (main cluster, Kafka **or** JanusGraph) to keep the VMs within their RAM.

### Web UIs

| UI | URL |
|---|---|
| HDFS NameNode | `http://<master-ip>:9870` |
| YARN ResourceManager | `http://<master-ip>:8088` |
| MapReduce JobHistory | `http://<master-ip>:19888` |
| HiveServer2 | `http://<master-ip>:10002` |
| HBase Master | `http://<master-ip>:16010` |
| Jupyter (Kafka lab) | `http://<master-ip>:8888` |
| JanusGraph (Gremlin) | `ws://<master-ip>:8182/gremlin` |

`terraform -chdir=terraform output web_uis` prints the main links with the real IP.

## Labs

### Kafka streaming

Only **ZooKeeper + Kafka** are needed.

```bash
ansible-playbook playbooks/start_kafka.yml     # quorum + 3 brokers + topic INGTopic (3 partitions, RF 2)
```

Then, on `master` as `hadoop`:

```bash
jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser --notebook-dir=~/notebooks
```

1. Open `http://<master-ip>:8888`. Use the token printed in the terminal.
2. Open `kafka_ingtopic_stream.ipynb`.
3. Run cell 1 (configuration), then cell 2 (the producer sends 1 number per second),
   then cell 3 (the consumer shows a live chart).
4. To stop: press **Interrupt**, run cell 4, press `Ctrl+C` in the terminal,
   then run `ansible-playbook playbooks/stop_kafka.yml`.

### JanusGraph

Needs **ZooKeeper + HDFS + HBase**. The graph is stored in the HBase table `janusgraph`,
and the search index is Lucene in `~/janusgraph/data/index`.

```bash
ansible-playbook playbooks/start_janusgraph.yml
```

Then, on `master` as `hadoop`:

```bash
cd ~/janusgraph && bin/gremlin.sh
```

```groovy
:remote connect tinkerpop.server conf/remote.yaml session
:remote console
g.addV('person').property('name', 'alice').next()
g.V().has('name', 'alice').valueMap()
```

Stop it with `ansible-playbook playbooks/stop_janusgraph.yml`.

### Hive, HBase and MapReduce

```bash
beeline -u jdbc:hive2://master:10000 -n hadoop
```
```sql
CREATE TABLE test (id INT, name STRING);
INSERT INTO test VALUES (1, 'a'), (2, 'b');   -- runs a MapReduce job on YARN
SELECT * FROM test;
```

```bash
hbase shell
```
```
status                                   # 1 active master, 1 backup masters, 2 servers
create 't1', 'cf'
put 't1', 'r1', 'cf:a', 'value1'
scan 't1'
```

```bash
hadoop jar ~/hadoop/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.3.6.jar pi 2 10
```

## Manual commands

You can do everything without Ansible. Connect first:

```bash
ssh ubuntu@<master-ip>
sudo -iu hadoop        # loads PATH and env; can ssh to master, datanode1, datanode2 without a password
```

<details>
<summary><b>Start the main cluster</b> (ZooKeeper → HDFS → YARN → Hive → HBase)</summary>

```bash
# 0. ZooKeeper on the 3 nodes, then check: 1 leader + 2 followers
for n in master datanode1 datanode2; do ssh $n '~/zookeeper/bin/zkServer.sh start'; done
for n in master datanode1 datanode2; do ssh $n '~/zookeeper/bin/zkServer.sh status'; done

# 1. HDFS (NameNode on master, DataNodes on datanode1/2)
start-dfs.sh

# 2. YARN (ResourceManager on master, NodeManagers on datanode1/2)
start-yarn.sh

# 3. MapReduce JobHistory server
mapred --daemon start historyserver

# 4. Hive Metastore (log: ~/hive-metastore.log), then wait for port 9083
nohup ~/hive/bin/hive --service metastore > ~/hive-metastore.log 2>&1 &
sleep 10 && ss -ltn | grep 9083

# 5. HiveServer2 (log: ~/hiveserver2.log, port 10000)
nohup ~/hive/bin/hive --service hiveserver2 > ~/hiveserver2.log 2>&1 &

# 6. Wait for HDFS to leave safe mode (HBase cannot write before that)
hdfs dfsadmin -safemode wait

# 7. HBase HA (HMaster on master, backup on datanode1, RegionServers on datanode1/2)
start-hbase.sh
```

First start only (Ansible does it for you):

```bash
hdfs dfs -mkdir -p /user/hive/warehouse /tmp/hive
hdfs dfs -chmod 777 /user/hive/warehouse /tmp/hive
```
</details>

<details>
<summary><b>Stop the main cluster</b> (HBase → Hive → YARN → HDFS → ZooKeeper)</summary>

Stop Kafka and JanusGraph first if they run (see below).

```bash
# 1. HBase. Do NOT use stop-hbase.sh: in 2.5.12 it hangs.
hbase master stop --shutDownCluster

# 2. Repeat until no HMaster / HRegionServer is left on any node
for n in master datanode1 datanode2; do echo "== $n"; ssh $n jps | grep -E 'HMaster|HRegionServer'; done

# 3. Hive
pkill -f 'org.apache.hive.service.server.HiveServer2'
pkill -f 'org.apache.hadoop.hive.metastore.HiveMetaStore'

# 4. YARN and JobHistory
mapred --daemon stop historyserver
stop-yarn.sh

# 5. HDFS
stop-dfs.sh

# 6. ZooKeeper last (HBase needs it to shut down)
for n in master datanode1 datanode2; do ssh $n '~/zookeeper/bin/zkServer.sh stop'; done
```
</details>

<details>
<summary><b>Kafka lab by hand</b></summary>

```bash
# 1. ZooKeeper
for n in master datanode1 datanode2; do ssh $n '~/zookeeper/bin/zkServer.sh start'; done

# 2. One broker per node (512 MB heap)
for n in master datanode1 datanode2; do ssh $n 'export KAFKA_HEAP_OPTS="-Xmx512M -Xms512M"; ~/kafka/bin/kafka-server-start.sh -daemon ~/kafka/config/server.properties'; done

# 3. Check the 3 brokers are registered (expect [1, 2, 3])
~/zookeeper/bin/zkCli.sh -server master:2181 ls /kafka/brokers/ids

# 4. Create and describe the topic
~/kafka/bin/kafka-topics.sh --create --if-not-exists --topic INGTopic \
  --partitions 3 --replication-factor 2 --bootstrap-server master:9092
~/kafka/bin/kafka-topics.sh --describe --topic INGTopic --bootstrap-server master:9092

# 5. Console test (two terminals)
~/kafka/bin/kafka-console-producer.sh --topic INGTopic --bootstrap-server master:9092
~/kafka/bin/kafka-console-consumer.sh --topic INGTopic --from-beginning --bootstrap-server master:9092

# Stop: brokers first, then ZooKeeper
for n in master datanode1 datanode2; do ssh $n '~/kafka/bin/kafka-server-stop.sh'; done
for n in master datanode1 datanode2; do ssh $n '~/zookeeper/bin/zkServer.sh stop'; done
```
</details>

<details>
<summary><b>JanusGraph lab by hand</b></summary>

```bash
# 1. ZooKeeper, HDFS, HBase
for n in master datanode1 datanode2; do ssh $n '~/zookeeper/bin/zkServer.sh start'; done
start-dfs.sh && hdfs dfsadmin -safemode wait
start-hbase.sh
echo status | hbase shell -n                  # 1 active master, 1 backup masters, 2 servers

# 2. JanusGraph Server (port 8182, log: logs/janusgraph.log)
cd ~/janusgraph && export JAVA_OPTIONS="-Xms256m -Xmx768m"
bin/janusgraph-server.sh start conf/gremlin-server/gremlin-server-hbase.yaml
grep "Channel started" logs/janusgraph.log

# Stop: JanusGraph BEFORE HBase, then the normal stop
~/janusgraph/bin/janusgraph-server.sh stop
```
</details>

<details>
<summary><b>Health checks</b></summary>

| Command (as `hadoop` on master) | Expected |
|---|---|
| `jps` | NameNode, ResourceManager, HMaster, QuorumPeerMain, ... |
| `ssh datanode1 jps` | DataNode, NodeManager, HRegionServer, HMaster, QuorumPeerMain |
| `ssh datanode2 jps` | DataNode, NodeManager, HRegionServer, QuorumPeerMain |
| `hdfs dfsadmin -report` | `Live datanodes (2)` |
| `hdfs dfsadmin -safemode get` | `Safe mode is OFF` |
| `yarn node -list` | 2 nodes `RUNNING` |
| `echo status \| hbase shell -n` | `1 active master, 1 backup masters, 2 servers` |
| `~/zookeeper/bin/zkServer.sh status` | `Mode: leader` or `Mode: follower` |

All nodes at once, from your workstation:

```bash
cd ansible
ansible hadoop_cluster -b --become-user hadoop -m shell -a '/usr/lib/jvm/java-8-openjdk-amd64/bin/jps'
```
</details>

<details>
<summary><b>HBase failover test (HA)</b></summary>

```bash
ssh master 'pkill -f -- -Dproc_master'     # kill the active HMaster
sleep 40
echo status | hbase shell -n               # datanode1 is now the active master
start-hbase.sh                             # master comes back as the backup
```
</details>

## Shut down and destroy

```bash
# Shut down
cd ansible
ansible-playbook playbooks/stop_cluster.yml
ansible hadoop_cluster -b -m shell -a 'shutdown -h now' || true      # or use the Proxmox UI

# Back up later (the VMs start with Proxmox, on_boot = true)
ansible-playbook playbooks/start_cluster.yml

# Delete everything (all data is lost; the template and the token stay)
ansible-playbook playbooks/stop_cluster.yml
terraform -chdir=../terraform destroy
```

## Troubleshooting

<details>
<summary>Terraform / Proxmox</summary>

| Problem | Fix |
|---|---|
| 401 / permission denied | Check `PROXMOX_VE_API_TOKEN` (`user@realm!id=secret`) and that the token was created with `--privsep 0` |
| x509 certificate error | `proxmox_insecure = true` |
| Hangs on "waiting for agent" | Set `qemu_agent = false`, or install `qemu-guest-agent` in the template |
| Disk resize error | The template disk is not `scsi0`: set `disk_interface` |
| VMs have no Internet | Check `gateway`, `dns_servers` and the bridge |
</details>

<details>
<summary>Ansible</summary>

| Problem | Fix |
|---|---|
| `ansible all -m ping` fails | Wait for cloud-init. Check `ssh ubuntu@<ip>` and the IPs in `inventory.proxmox.ini` |
| `Could not get lock /var/lib/dpkg/lock` | cloud-init is still running: run `site.yml` again |
| `couldn't resolve module mysql_db` | `ansible-galaxy collection install -r requirements.yml` |
| A download fails | Run the playbook again (downloads retry; finished steps are skipped) |
</details>

<details>
<summary>Cluster services</summary>

| Problem | Fix |
|---|---|
| NameNode stays in safe mode | DataNodes are down: `ssh datanode1 jps`, see `~/hadoop/logs/` |
| DataNode does not start after a re-format | Cluster ID mismatch: on the datanodes `rm -rf ~/data/datanode/*`, then `start-dfs.sh` |
| MapReduce job stays `ACCEPTED` | A NodeManager is down: `yarn node -list` |
| HBase shows `0 servers` | HDFS is in safe mode, or ZooKeeper is down |
| `stop-hbase.sh` hangs | Known issue: use `hbase master stop --shutDownCluster` |
| Beeline: `Connection refused` on 10000 | HiveServer2 needs 30-60 s to start, see `~/hiveserver2.log` |
| Metastore does not start | See `~/hive-metastore.log`; `sudo systemctl status mysql` |
| ZooKeeper "already running" but it isn't | Stale PID: `rm ~/zookeeper/data/zookeeper_server.pid` (the Ansible start does it for you) |
| Kafka shows fewer than 3 broker ids | See `~/kafka/logs/server.log` on the missing node |
| JanusGraph does not open 8182 | HBase must be up first, see `~/janusgraph/logs/janusgraph.log` |
| A VM runs out of memory | Run one lab at a time, or raise `ram` in `terraform.tfvars` and run `terraform apply` |

Logs: `~/hadoop/logs`, `~/hbase/logs`, `~/zookeeper/logs`, `~/kafka/logs`,
`~/janusgraph/logs`, `~/hive-metastore.log`, `~/hiveserver2.log`.
</details>

## Project layout

| Path | Contents |
|---|---|
| `terraform/versions.tf` | Provider and connection (token from env or tfvars) |
| `terraform/variables.tf` | All settings, with validation of the node layout |
| `terraform/main.tf` | The 3 VMs, cloned from the cloud-init template |
| `terraform/inventory.tf` | Writes `ansible/inventory.proxmox.ini` |
| `terraform/terraform.tfvars.example` | Example settings, copy to `terraform.tfvars` |
| `ansible/site.yml` | Full installation |
| `ansible/playbooks/` | `start_` / `stop_` for the cluster, Kafka and JanusGraph |
| `ansible/roles/` | `common`, `hadoop`, `format_master`, `mysql`, `hive`, `zookeeper`, `hbase`, `kafka`, `jupyter`, `janusgraph` |
| `ansible/group_vars/all.yml` | Versions, paths, ports, memory, passwords |
| `ansible/requirements.yml` | Ansible collections |
| `docs/assets/` | Logo |
| `CHANGELOG.md` | Release notes |
| `LICENSE` | MIT license |

## Security

> [!WARNING]
> This is a **lab** setup. Don't expose it to the Internet.

- The default passwords are in `ansible/group_vars/all.yml` (MySQL root `root`, Hive `hive`/`hive`).
  Change them, or encrypt the file with `ansible-vault encrypt` and add `--ask-vault-pass` to the commands.
- The services have no authentication (no Kerberos) and listen on all interfaces. Keep the VMs on a private network.
- Never commit `terraform.tfvars`, `*.tfstate` or the API token. `.gitignore` already excludes them.

## License

[MIT](LICENSE). Built by [ahmad-bensalah](https://github.com/ahmad-bensalah).

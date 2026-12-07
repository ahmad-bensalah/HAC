# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-07

First public release.

### Added

- **Terraform for Proxmox VE** (`bpg/proxmox` 0.125): creates the 3 VMs (`master`, `datanode1`,
  `datanode2`) from an Ubuntu 22.04 cloud-init template, with static IPs and an SSH key, and
  writes the Ansible inventory. Credentials come from environment variables or a git-ignored
  `terraform.tfvars`.
- **Ansible roles** for Java 8, Hadoop 3.3.6 (HDFS, YARN, MapReduce), MySQL 8, Hive 3.1.3,
  ZooKeeper 3.8.3 (3-node quorum), HBase 2.5.12 HA, Kafka 3.9.2 (3 brokers), Jupyter and
  JanusGraph 1.0.1.
- **Playbooks** to start and stop the main cluster, the Kafka lab and the JanusGraph lab.
- `ansible/requirements.yml` for the Ansible collections.
- README with installation, daily use, labs, manual commands and troubleshooting.
- MIT license.

### Fixed

- MySQL: admin tasks log in through the unix socket (`auth_socket` on Ubuntu 22.04).
  The old `mysqladmin ping` check always succeeded, so the root password step never ran.
- Hive: the metastore schema is initialised only when `schematool -info` fails, and errors
  are no longer ignored.
- Hive HDFS directories: created after HDFS leaves safe mode, with `set -e`, so the marker
  file is written only on success.
- Start playbooks are safe to run again: each daemon starts only if it is not running.
- `stop_cluster.yml` stops Kafka before ZooKeeper.
- HiveServer2: `hadoop.proxyuser` settings added, so beeline/JDBC connections work.
- YARN: container sizes fit the 1536 MB NodeManagers, so MapReduce jobs no longer stay
  `ACCEPTED` forever.
- `/etc/hosts` keeps the cluster entries after a reboot (cloud-init template patched).
- The SSH key steps of the `common` role also work with `--limit`.

### Removed

- Vagrant (`Vagrantfile` and its static inventory), replaced by Terraform on Proxmox.

[1.0.0]: https://github.com/ahmad-bensalah/HAC/releases/tag/v1.0.0

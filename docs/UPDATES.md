# Updating an installed system

**Current update on the public server: 0.2.18 (development build 3304).** On 1 January 2027 I put 0.2.22 (build 3413) there for about half an hour and took it off again. It contains parts I am not ready to publish, and a system installed from the Preview 2.1 image did not find it: its update page said the server did not answer. I have not found the cause yet. 0.2.22 is a development build on my own HP EliteBook 840 G8, where it started at the first attempt with the driver domain and Wi-Fi up. What changed in it is in the [journal](https://dotrock.info/journal/2027-01-01-0-2-22-the-driver-domain-after-an-update.html).

The rest of this page describes the update system as of version 0.2.18 (development build 3304).

This page describes updates to an installed Aurea OS system as of version 0.2.18 (development build 3304). I tested earlier updates in QEMU and on my ASUS X555LA. The installation image for download is Preview 2.1, build 3306: the same version, a different build. See [INSTALL_DISK.md](INSTALL_DISK.md) for the disk layout.

I tested the update from 0.2.17 to 0.2.18 in QEMU with KVM, over the network with four cores, on two disks. One was freshly installed with 0.2.17. The other was installed with 0.2.15 and had reached 0.2.17 through an update, like my laptops. Both started build 3304 with its driver domain and started again after a power cut. The update replaced 9 files and kept 127. No files were missing. The first build for this version, 3303, passed on the fresh disk and failed on the updated one: the driver domain refused its new files and the system would have come up without Wi-Fi. I did not publish it. I haven't tested 0.2.18 with one core, from a stick or on either laptop.

## Over the network

An update consists of a signed list (Ed25519) and a compressed pack. The key used to sign system updates is not in the source. The update system compares build numbers only.

Settings has an update page with a button that asks the update server. In the Aura terminal the command is `update check`, and `update status` shows what the update is doing. Installing asks for an administrator's approval. The new build starts with the next restart.

The system checks the update against the signed list and writes the new build to the spare start partition. The two start partitions, A and B, take turns. The new build is tried once. If it fails to start, the system returns to the previous build.

The recovery partition is refreshed with the build that is being replaced.

## Files on the system volume

An update can also contain program and runtime files. The system puts them in place on the system volume at the first start of the new build. If the new build does not start, it is meant to take those files back as well. I have tested bringing the new files into place in a virtual machine and on the laptop. The way back is covered by host tests only, including a power cut between each pair of renames.

## From an installation stick

An installed system can be updated without a network. Start from a current installation stick and choose "Update AureaOS on this computer". The installer copies the build from the stick into the spare start partition. The account, files and settings stay. The choices on the stick are described in [INSTALL_DISK.md](INSTALL_DISK.md).

I needed this for builds 3218 and 3219. They could download and check an update but failed with "The start partition could not be named" because a guard in the partition code refused changes on the system disk. My laptop was on build 3219. I tested the stick update in a virtual machine using the same image, then on the laptop. It started into version 0.2.8 and then took 0.2.9 over the network.

I also fixed a case where the system counted the previous network update as failed after the first start from a stick update and took its program files back. After a stick update the files on the system volume now stay as they are.

From now on I release a build only after a virtual machine has installed the following build from it.

## Damaged downloads

When a download fails its check, it is removed. At the next attempt the system fetches it again. I tested this in a virtual machine with a deliberately damaged file. The next attempt downloaded and installed the update.

In build 3236 the spare start partition is emptied before the check. A damaged download therefore costs the previous build as the way back. The running system is not touched. I have corrected the order in the source. The correction is not in a build yet.

## What I have verified

| Test | Where I have verified it |
|---|---|
| Network update | QEMU and ASUS X555LA |
| Update from the stick | QEMU and ASUS X555LA |
| Putting new program and runtime files in place | QEMU and ASUS X555LA |
| Taking program and runtime files back after a failed start | Host tests only |
| Refreshing the recovery partition | QEMU |
| Fetching a damaged download again | QEMU, with a deliberately damaged file |

On both the virtual machine and the laptop I updated from build 3211 to 3213. The laptop's start report named build 3213 as the running build and 3211 as the fallback. The laptop later took the stick update to 0.2.8 and the network update to 0.2.9.

The HP EliteBook 840 G8 took the update to 0.2.18 (build 3304) over wireless on 29 December 2026 and started it.

## Known faults

- Downloads are slower than the line allows. I saw about 200 KB/s in a virtual machine.
- A download that fails its check can cost the previous build as the way back, as described above.
- The first press of "Update" on the installation stick can answer "The disk could not be read. Try again in a moment." The second press works.

The other known faults are in [LIMITATIONS.md](LIMITATIONS.md).

## Version numbers

I write versions as `major.minor.update (build N)`. The build number rises with every build and is never used twice. The update number rises with every update I publish on the update server, and the minor number with every new installation image. Builds up to and including 3236 still display the old spelling with a leading zero in the minor number. I write it as 0.2.9.

The system information also shows the kind of build: `Build type: Development, State: Release`. Working builds and the updates from the update server are `Development`. An image published for download is a numbered preview. The next one will be Preview 2.1. Preview 3 is reserved for the build with a hardware graphics driver.

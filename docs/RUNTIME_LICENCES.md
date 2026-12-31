# Runtime licences and installation media

## Windows

Aurea OS does not distribute Windows, a Windows installation image, an activation key or a prebuilt Windows runtime. The Windows program tests listed in [PROGRAMS.md](PROGRAMS.md) used a separately prepared installation.

Microsoft provides [Windows installation media](https://www.microsoft.com/software-download/windows11). Check the [terms for your edition and licence](https://www.microsoft.com/useterms/) before using Windows in a virtual machine. A download does not grant a licence. Check the rights for each instance you plan to run.

The public Aurea OS download has no end-to-end Windows setup wizard. I have not verified a procedure for turning an ISO into a working runtime on that image. Runtime Manager controls a prepared runtime. The option to switch off its hidden desktop does not install Windows or activate it.

For an existing Windows 11 installation, open **Settings > System > Activation** inside Windows to check its status or change a product key. See [Microsoft's activation instructions](https://support.microsoft.com/en-us/windows/activate-windows-c39005d4-95ee-b91e-b399-2820fda32227). An activation control in Aurea OS has not been verified. Keep product keys out of logs, issue reports and screenshots.

## Linux

The development build uses separate Linux environments for device drivers, file systems and Linux applications. These have different configurations and different user-space packages. A licence for one component does not cover the others.

The kernels use Linux 6.18.49. The [Linux kernel licensing rules](https://docs.kernel.org/process/license-rules.html) describe GPL-2.0-only and the Linux syscall exception. A source package for a build needs to match its configurations, patches, modules and build scripts. The driver domain includes firmware with separate redistribution terms. The application runtime also includes Ubuntu packages with their own copyright and licence notices.

The [third-party notices for Milestone 1.1](../THIRD_PARTY_NOTICES.md) describe that image. Its source archive is specific to that release. Preview 2.1 has its own two files on its [release page](https://github.com/K66773/AureaOS/releases/tag/preview-2.1): `THIRD_PARTY_NOTICES.txt` and `AureaOS-Preview-2.1-third-party-source.tar`. The notices name the points I could not prove.

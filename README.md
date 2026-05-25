# Custom AArch64 Linux Embedded Graphics Stack with Qt6 & Wayland/Weston

A production-grade, hardware-accelerated embedded Linux image built from scratch using the **Yocto Project 5.0 (Scarthgap)** distribution framework. This project demonstrates full cross-compilation target routing for an **ARM64 (Cortex-A57)** processor, implementing a modern Wayland/Weston display server alongside native Qt6 and GTK+3 application runtimes inside a high-performance QEMU emulation sandbox.

---

## 🛠️ Build System & Target Architecture
* **Host Workstation OS:** Ubuntu Linux Workstation (Native Build Host)
* **Build System Toolchain:** Yocto Project / BitBake (Poky Release 5.0 Scarthgap)
* **Target Architecture:** ARM64 Virtual Workstation (`qemuarm64` / Cortex-A57)
* **Graphics API Layer:** OpenGL ES / EGL (Mesa Graphic Buffers)
* **Display Compositor:** Weston 13.0.1 (Wayland Reference Engine)
* **Application Frameworks:** Qt 6.8.4 & GTK+ 3.24.41

---

## 📊 Troubleshooting Ledger: Errors Faced & Engineering Solutions

Building an embedded graphical user interface stack requires managing explicit interaction between compilation rules and target environment abstractions. Below is the documentation of production hurdles encountered during this architecture's implementation and the solutions deployed.

### 🔥 Roadblock 1: DNF Root File System Composition Failure (`do_rootfs`)
#### **The Error:**

```text
ERROR: core-image-weston-1.0-r0 do_rootfs: Could not invoke dnf.
No match for argument: qtdeclarative-examples
Error: Unable to find a match: qtdeclarative-examples
Root Cause Analysis:

By default, optimization settings in meta-qt6 turn OFF compilation metrics for heavy example packages to optimize image storage constraints. Because the packages were never built, the package manager (dnf) failed to resolve dependencies during rootfs assembly.
The Solution:

    Cleaned the local package staging directory using bitbake -c clean core-image-weston.

    Modified the configuration to reference explicit framework tools (qtdeclarative-tools), forcing the image to securely pack the required compilation tools and binary script interpreters.

### 🔥 Roadblock 2: Wayland Graphical Interface Socket Misalignment
#### **The Error:**

```text
(gtk3-demo:407): Gtk-WARNING **: cannot open display:
Or alternatively:
Failed to create wl_display (No such file or directory)
qt.qpa.plugin: Could not load the Qt platform plugin "wayland"

Root Cause Analysis:

Accessing an embedded image via a non-interactive SSH session (root@192.168.7.2) detaches the active terminal session from the display server's context. Applications default to searching for a server file path named wayland-0 inside the root location (/run/user/0). However, the active Weston instance initializes within unprivileged user space using a sequenced instance ID (/run/user/1000/wayland-1).
The Solution:

Ran runtime environment path scanning over the SSH tunnel to isolate the listening socket connection node:

Bash

ssh root@192.168.7.2 "find /run /var/run -name 'wayland*'"

Exported the corrected structural context paths to the application execution wrapper before launching:

Bash

export XDG_RUNTIME_DIR=/run/user/1000
export WAYLAND_DISPLAY=wayland-1

### 🔥 Roadblock 3: Mesa Zink Driver Translation Crash
#### **The Error:**

```text
MESA: error: ZINK: vkCreateInstance failed (VK_ERROR_INCOMPATIBLE_DRIVER)
libEGL warning: egl: failed to create dri2 screen
This application failed to start because no Qt platform plugin could be initialized.

Root Cause Analysis:

The Qt Quick graphics pipeline natively attempts to bind directly to Vulkan hardware-acceleration API configurations. Inside an emulated QEMU instance, standard virtual GPU devices pass down OpenGL ES structures, not raw Vulkan driver contexts. Mesa's universal compatibility wrapper (Zink) automatically attempted to translate these instructions and panicked when a Vulkan instance driver failed to respond.
The Solution:

Instructed the high-level application framework engine to bypass the Vulkan translation loops entirely and utilize crisp, software-accelerated canvas processing instructions by adding an execution backend override flag:
Bash

export QT_QUICK_BACKEND=software


---

### 📂 README.md — Part 2 (Deployment Steps & Manifest)

```markdown
---

## 🚀 Complete Step-by-Step Production Deployment

### 1. Project Initialization & Layer Extraction
Clone the official metadata layer repositories onto your host workstation and check out matching release branches to ensure complete layer compatibility:
```bash
cd ~/poky
git clone [https://git.openembedded.org/meta-openembedded](https://git.openembedded.org/meta-openembedded) -b scarthgap
git clone [https://code.qt.io/yocto/meta-qt6.git](https://code.qt.io/yocto/meta-qt6.git) -b scarthgap

Initialize your build environment workspace:

Bash

source oe-init-build-env ~/arm64

Inject the required dependency layers into your working project profile:

Bash

bitbake-layers add-layer ~/poky/meta-openembedded/meta-oe
bitbake-layers add-layer ~/poky/meta-openembedded/meta-python
bitbake-layers add-layer ~/poky/meta-qt6


2. Global Environment Configurations

Open your configuration setup file (conf/local.conf) and append the following directives to define global parameters and image contents:
Code snippet

Target Hardware Machine Settings
MACHINE = "qemuarm64"

Global Graphics Feature Parameters
QT_EDITION = "opensource"
DISTRO_FEATURES:append = " wayland opengl"

Verified Target Packages Block
IMAGE_INSTALL:append = " \
    qtbase \
    qtbase-plugins \
    qtbase-qmlplugins \
    qtdeclarative \
    qtdeclarative-plugins \
    qtdeclarative-qmlplugins \
    qtdeclarative-tools \
    qtwayland \
    qtwayland-plugins \
    qtwayland-qmlplugins \
    gtk+3-demo \
"

3. Image Compilation & Boot Operations

Compile the entire root filesystem and kernel configuration matrix:
Bash

bitbake core-image-weston

Note: This utilizes BitBake's SSTATE shared cache framework, dramatically reducing successive deployment compilation durations.

Launch the fully emulated target using QEMU's high-performance virtual graphic device allocations:
Bash

runqemu qemuarm64

4. Interactive Execution Verification (Via Host Terminal Bridge)

With the emulated OS running, open a matching terminal workspace tab on your host system to securely verify both graphics toolkits without interacting with the QEMU display window.
A. Verify Package Metadata Verification Matrix:

Verify the presence of all active compiled library modules on the file system:
Bash

ssh root@192.168.7.2 "ls -la /usr/bin/qml* /usr/bin/gtk3*"

B. Launch GTK+3 Code Demonstration Suite:
Bash

ssh root@192.168.7.2 "export XDG_RUNTIME_DIR=/run/user/1000; export WAYLAND_DISPLAY=wayland-1; /usr/bin/gtk3-demo"

C. Push and Launch a Custom Fluid Qt6 Application:

Create a small testing layout file on your host machine named test_qt.qml:
QML

import QtQuick

Window {
    width: 400
    height: 300
    visible: true
    color: "#1a1a2e"

    Text {
        anchors.centerIn: parent
        text: "Qt6 Engine Active!"
        color: "#00ecff"
        font.pixelSize: 24
        font.bold: true
    }
}

Copy the file onto the active emulator targets root layout:
Bash

scp test_qt.qml root@192.168.7.2:/tmp/

Trigger the execution engine using the software backend rendering fallback configuration parameter:
Bash

ssh root@192.168.7.2 "export XDG_RUNTIME_DIR=/run/user/1000; export WAYLAND_DISPLAY=wayland-1; export QT_QUICK_BACKEND=software; /usr/bin/qml -platform wayland /tmp/test_qt.qml"

📄 Manifest Snapshot Validation

Below is a verified excerpt from the compiled core-image-weston-qemuarm64.rootfs.manifest, validating the successful delivery of our core UI runtimes:

    weston (13.0.1)

    gtk+3-demo (3.24.41)

    qtbase (6.8.4)

    qtdeclarative (6.8.4)

    qtwayland (6.8.4)

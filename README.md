libGPIOD_litedyn
===================

It is free pascal bindings and wrapper around GPIOD library. The libgpiod project provides a low-level C library, bindings to high-level languages and tools for interacting with the GPIO (General Purpose Input/Output) lines on Linux systems. The repository provides bindings (static and dynamic) for the libGPIOD library in the old version 1.x and in the new version 2.x, as well as wrappers for object pascal based on interfaces.

### Warnings

Bindings for the library version 2.x are poorly tested. Use it at your own risk. Feedback is welcome.
 
### Requirements

* [Free Pascal Compiler](http://freepascal.org)
* [Lazarus IDE](http://www.lazarus.freepascal.org/) (optional)
* [GPIOD v.1.x](https://git.kernel.org/pub/scm/libs/libgpiod/libgpiod.git/)
* [GPIOD v.2.x](https://github.com/brgl/libgpiod)
* [GPIOD v.2.x docs](https://libgpiod.readthedocs.io/en/latest/)


### Installation

Get the sources and add the *src* directory to the project search path. For the Lazarus development environment, you can install the *libgpiodxlite_ilya2ik.lpk* package for your project. For FPC add the *src* directory to the *fpc.cfg* file.

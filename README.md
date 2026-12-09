<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)"  srcset="docs/public/logo-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/public/logo.svg">
  <img src="docs/public/logo.svg" alt="FUNDAL, the drum bridge between host and device" width="320">
</picture>

#### *Device memory in Fortran, one API for every backend*

### **F**ortran **UN**ified **D**evice **A**cceleration **L**ibrary

> Allocate, copy and free device memory from Fortran with one API, whether the code is built for OpenACC, for OpenMP
> offload, or for the CPU alone. The backend is a compile-time choice; the calls stay the same.

[![Version](https://img.shields.io/github/v/release/szaghi/FUNDAL?label=version)](https://github.com/szaghi/FUNDAL/releases)
[![CI](https://github.com/szaghi/FUNDAL/actions/workflows/ci.yml/badge.svg)](https://github.com/szaghi/FUNDAL/actions/workflows/ci.yml)
[![Fortran](https://img.shields.io/badge/Fortran-modern-734f96?logo=fortran&logoColor=white)](https://fortran-lang.org/)
[![License: GPL v3](https://img.shields.io/badge/license-GPL%20v3-blue)](LICENSE.gpl3.md)
[![License: BSD-2](https://img.shields.io/badge/license-BSD--2--Clause-blue)](LICENSE.bsd-2.md)
[![License: BSD-3](https://img.shields.io/badge/license-BSD--3--Clause-blue)](LICENSE.bsd-3.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE.mit.md)

<div>
<table>
<tr>
<td><b>🔀 One API, three builds</b><br><sub>OpenACC (nvfortran, gfortran), OpenMP offload (ifx, amdflang) or the compile-time CPU mode: the same <code>dev_*</code> calls, the backend chosen by a preprocessor macro. <a href="https://szaghi.github.io/FUNDAL/guide/concepts">Concepts</a></sub></td>
<td><b>🧱 Device arrays as Fortran pointers</b><br><sub><code>dev_alloc</code> returns a pointer to device memory with the bounds you ask for, ranks 1 to 7, six integer and real kinds, an optional initial value set on the device. <a href="https://szaghi.github.io/FUNDAL/reference/structured">Structured memory</a></sub></td>
</tr>
<tr>
<td><b>🔄 Explicit copies</b><br><sub><code>dev_memcpy_to_device</code> and <code>dev_memcpy_from_device</code> move data between host and device; <code>dev_assign_*</code> allocate and copy in one call, transposed copies reorder indexes. <a href="https://szaghi.github.io/FUNDAL/reference/structured#copies">Copies</a></sub></td>
<td><b>📦 Host arrays mapped to the device</b><br><sub>The unstructured model: <code>dev_alloc_unstr</code> maps an existing host allocatable to the device, the <code>dev_memcpy_*_unstr</code> calls keep the two copies in step. <a href="https://szaghi.github.io/FUNDAL/reference/unstructured">Unstructured memory</a></sub></td>
</tr>
<tr>
<td><b>🧩 Portable kernels</b><br><sub><code>fundal.H</code> defines the clauses that differ between backends and compilers, so one loop carries both the OpenACC and the OpenMP directive. <a href="https://szaghi.github.io/FUNDAL/reference/macros">Macros</a></sub></td>
<td><b>🛑 No silent host fallback</b><br><sub><code>dev_init</code> reports a run that found no device, and <code>require_device=.true.</code> (or the environment) turns it into an error for production runs. <a href="https://szaghi.github.io/FUNDAL/reference/devices#host-fallback">Host fallback</a></sub></td>
</tr>
<tr>
<td><b>🔎 Allocation registry</b><br><sub>Every structured allocation is recorded with its size, device and label: <code>dev_free</code> frees on the right device and catches double frees, <code>dev_alloc_report</code> finds leaks. <a href="https://szaghi.github.io/FUNDAL/reference/registry">Registry</a></sub></td>
<td><b>🌐 Several devices with MPI</b><br><sub>FUNDAL itself is MPI-free: split the node communicator with your MPI (bare calls or your handler), then <code>dev_init(local_rank=node_rank)</code> gives each rank a device of its node. <a href="https://szaghi.github.io/FUNDAL/reference/mpi">MPI</a></sub></td>
</tr>
</table>
</div>

<table>
<tr>
<td width="33%"><a href="https://szaghi.github.io/FUNDAL/cookbook/kernels"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/public/gallery/kernels-dark.svg"><img src="docs/public/gallery/kernels.svg" alt="Three kernels of the cookbook run on the host: a collapsed nested loop, a sum and max reduction, a Jacobi solver converged in 864 iterations"></picture></a><br><sub><b>Portable kernels</b>: a nested loop, a reduction, a Jacobi solver</sub></td>
<td width="33%"><a href="https://szaghi.github.io/FUNDAL/cookbook/debugging"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/public/gallery/registry-dark.svg"><img src="docs/public/gallery/registry.svg" alt="The allocation registry at work: a leaked buffer reported with its label, a double free refused with error 103, a free on the wrong device refused with error 104"></picture></a><br><sub><b>Allocation registry</b>: a leak, a double free, the wrong device</sub></td>
<td width="33%"><a href="https://szaghi.github.io/FUNDAL/cookbook/mpi"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/public/gallery/mpi-dark.svg"><img src="docs/public/gallery/mpi.svg" alt="Two MPI ranks: each gets a device of its node from its local rank, then a global sum of device results"></picture></a><br><sub><b>Several devices with MPI</b>: a device per rank, a global sum</sub></td>
</tr>
</table>

**[Full documentation](https://szaghi.github.io/FUNDAL/)**: [start](https://szaghi.github.io/FUNDAL/guide/) · [tutorial](https://szaghi.github.io/FUNDAL/guide/tutorial/) · [cookbook](https://szaghi.github.io/FUNDAL/cookbook/) · [reference](https://szaghi.github.io/FUNDAL/reference/) · [API](https://szaghi.github.io/FUNDAL/api/)

</div>

---

## Quick start

```bash
git clone https://github.com/szaghi/FUNDAL && cd FUNDAL
fobis build --mode fundal-lib-gnu                             # build/fobis-lib-gnu/libfundal.a, compile-time CPU mode
fobis build --mode fundal-test-oac-gnu && bash scripts/run_tests.sh   # 22 tests, gfortran + OpenACC on the host, as the CI
```

or download and build the latest release in one line, into `~/.local` (the
[installation page](https://szaghi.github.io/FUNDAL/guide/install) has its options and the device builds):

```bash
curl -fsSL https://github.com/szaghi/FUNDAL/releases/latest/download/install.sh | bash
```

as a FoBiS dependency, in the `fobos` of your project (then `fobis fetch`; your build mode adds FUNDAL's macros and
`src/lib` to the include path, see [Use FUNDAL in your project](https://szaghi.github.io/FUNDAL/guide/install#use-fundal-in-your-project)):

```ini
[dependencies]
deps_dir = src/third_party
FUNDAL   = https://github.com/szaghi/FUNDAL :: branch=main
```

or as an fpm dependency, in your `fpm.toml`:

```toml
[dependencies]
FUNDAL = { git = "https://github.com/szaghi/FUNDAL", branch = "main" }
```

A whole FUNDAL program: it allocates an array on the device, copies data to it, runs a kernel there and copies the
result back.

```fortran
#include "fundal.H"

program quickstart
!< A first FUNDAL program: device memory, copies, a kernel.
use, intrinsic :: iso_fortran_env, only : I4P=>int32, R8P=>real64
use            :: fundal
implicit none
integer(I4P), parameter :: n=8              ! array size
real(R8P), pointer      :: a_dev(:)=>null() ! device memory
real(R8P)               :: a(n)             ! host memory
integer(I4P)            :: i                ! counter
integer(I4P)            :: ierr             ! error status

call dev_init                                          ! select the device
call dev_alloc(fptr_dev=a_dev, ubounds=[n], ierr=ierr) ! allocate on the device
if (ierr /= 0) error stop 'device allocation failed'
a = [(real(i, R8P), i=1, n)]
call dev_memcpy_to_device(dst=a_dev, src=a)            ! host -> device

!$acc parallel loop DEVICEVAR(a_dev)
!$omp OMPLOOP DEVICEPTR(a_dev)
do i=1, n                                              ! a kernel, on the device
   a_dev(i) = 2._R8P * a_dev(i)
enddo

call dev_memcpy_from_device(dst=a, src=a_dev)          ! device -> host
call dev_free(a_dev)                                   ! release the device memory
print '(A,*(F5.1))', 'a:', a
print '(A,L1)', 'doubled on the device: ', all(a == [(2._R8P * i, i=1, n)])
endprogram quickstart
```

`DEVICEVAR`, `DEVICEPTR` and `OMPLOOP` come from `fundal.H`: the compiler reads the directive of the backend it builds
for. Build FUNDAL and the program with the same macros, as the
[installation page](https://szaghi.github.io/FUNDAL/guide/install#use-fundal-in-your-project) shows for each compiler.

The [tutorial](https://szaghi.github.io/FUNDAL/guide/tutorial/) grows one program, a 1-D heat solver, from a first
device array to MPI and production checks; the [cookbook](https://szaghi.github.io/FUNDAL/cookbook/) has short recipes
for memory, kernels, MPI and debugging; the [reference](https://szaghi.github.io/FUNDAL/reference/) gives every
procedure with its exact signature, every macro, error code and global variable.

## Authors

**[Stefano Zaghi](https://github.com/szaghi)** · stefano.zaghi@cnr.it
> *Chief Yak Shaver & Serial Library Resurrector* — wrapped `acc_malloc` and `omp_target_alloc` behind one name, six kinds and seven ranks deep, then built a registry to catch his own double frees

**[Giacomo Rossi](https://github.com/giacrossi)** · giacomo.rossi@amd.com
> *High Priest of the GPU & Exorcist of Data Races* — brought amdflang and the HIP runtime into the fold: every `-DDEV_HIP` in here answers to him

**[Andrea di Mascio](mailto:andrea.dimascio@univaq.it)** · andrea.dimascio@univaq.it
> *Lord of the Lower Bounds* — co-author of an API in which a device array starts at whatever index you ask, as Fortran intended

**[Francesco Salvadore](mailto:f.salvadore@cineca.it)** · f.salvadore@cineca.it
> *Gatekeeper of the Two Backends* — co-author of an API that makes OpenACC and OpenMP answer to the same `dev_*` call

Contributions are welcome: see the [Contributing](https://szaghi.github.io/FUNDAL/guide/contributing) page.

## License

FUNDAL is available under your choice of license:

| License | SPDX | File |
|---|---|---|
| GNU General Public License v3 | `GPL-3.0-or-later` | [LICENSE.gpl3.md](LICENSE.gpl3.md) |
| BSD 2-Clause | `BSD-2-Clause` | [LICENSE.bsd-2.md](LICENSE.bsd-2.md) |
| BSD 3-Clause | `BSD-3-Clause` | [LICENSE.bsd-3.md](LICENSE.bsd-3.md) |
| MIT | `MIT` | [LICENSE.mit.md](LICENSE.mit.md) |

© [Stefano Zaghi](https://github.com/szaghi)

---
layout: home

hero:
  name: FUNDAL
  text: Device memory in Fortran, one API for every backend
  tagline: "Fortran UNified Device Acceleration Library: Allocate, copy and free device memory from Fortran with one API, whether the code is built for OpenACC, for OpenMP offload, or for the CPU alone. The backend is a compile-time choice; the calls stay the same."
  image:
    light: /logo.svg
    dark: /logo-dark.svg
    alt: FUNDAL (Fortran UNified Device Acceleration Library), the drum bridge between host and device
  actions:
    - theme: brand
      text: Quick start
      link: /guide/
    - theme: alt
      text: Tutorial
      link: /guide/tutorial/
    - theme: alt
      text: Cookbook
      link: /cookbook/
    - theme: alt
      text: Reference
      link: /reference/
    - theme: alt
      text: API
      link: /api/
    - theme: alt
      text: View on GitHub
      link: https://github.com/szaghi/FUNDAL

features:
  - icon:
      light: /icons/one-api.svg
      dark: /icons/one-api-dark.svg
      width: 44
      height: 44
    title: One API, three builds
    details: "OpenACC (nvfortran, gfortran), OpenMP offload (ifx, amdflang) or the compile-time CPU mode: the same dev_* calls, the backend chosen by a preprocessor macro."
    link: /guide/concepts
    linkText: Concepts
  - icon:
      light: /icons/device-arrays.svg
      dark: /icons/device-arrays-dark.svg
      width: 44
      height: 44
    title: Device arrays as Fortran pointers
    details: "dev_alloc returns a pointer to device memory with the bounds you ask for, ranks 1 to 7, six integer and real kinds, an optional initial value set on the device."
    link: /reference/structured
    linkText: Structured memory
  - icon:
      light: /icons/explicit-copies.svg
      dark: /icons/explicit-copies-dark.svg
      width: 44
      height: 44
    title: Explicit copies
    details: "dev_memcpy_to_device and dev_memcpy_from_device move data between host and device; dev_assign_* allocate and copy in one call, transposed copies reorder indexes."
    link: /reference/structured#copies
    linkText: Copies
  - icon:
      light: /icons/mapped-host-arrays.svg
      dark: /icons/mapped-host-arrays-dark.svg
      width: 44
      height: 44
    title: Host arrays mapped to the device
    details: "The unstructured model: dev_alloc_unstr maps an existing host allocatable to the device, the dev_memcpy_*_unstr calls keep the two copies in step."
    link: /reference/unstructured
    linkText: Unstructured memory
  - icon:
      light: /icons/portable-kernels.svg
      dark: /icons/portable-kernels-dark.svg
      width: 44
      height: 44
    title: Portable kernels
    details: "fundal.H defines the clauses that differ between backends and compilers, so one loop carries both the OpenACC and the OpenMP directive."
    link: /reference/macros
    linkText: Macros
  - icon:
      light: /icons/no-host-fallback.svg
      dark: /icons/no-host-fallback-dark.svg
      width: 44
      height: 44
    title: No silent host fallback
    details: "dev_init reports a run that found no device, and require_device=.true. (or the environment) turns it into an error for production runs."
    link: /reference/devices#host-fallback
    linkText: Host fallback
  - icon:
      light: /icons/allocation-registry.svg
      dark: /icons/allocation-registry-dark.svg
      width: 44
      height: 44
    title: Allocation registry
    details: "Every structured allocation is recorded with its size, device and label: dev_free frees on the right device and catches double frees, dev_alloc_report finds leaks."
    link: /reference/registry
    linkText: Registry
  - icon:
      light: /icons/mpi-devices.svg
      dark: /icons/mpi-devices-dark.svg
      width: 44
      height: 44
    title: Several devices with MPI
    details: "FUNDAL itself is MPI-free: split the node communicator with your MPI (bare calls or your handler), then dev_init(local_rank=node_rank) gives each rank a device of its node."
    link: /reference/mpi
    linkText: MPI
---

<script setup>
import { withBase } from 'vitepress'
import { VPTeamMembers } from 'vitepress/theme-without-fonts'

const authors = [
  {
    avatar: 'https://github.com/szaghi.png',
    name: 'Stefano Zaghi',
    title: 'Chief Yak Shaver & Serial Library Resurrector',
    desc: 'Wrapped acc_malloc and omp_target_alloc behind one name, six kinds and seven ranks deep, then built a registry to catch his own double frees.',
    links: [{ icon: 'github', link: 'https://github.com/szaghi' }],
  },
  {
    avatar: 'https://github.com/giacrossi.png',
    name: 'Giacomo Rossi',
    title: 'High Priest of the GPU & Exorcist of Data Races',
    desc: 'Brought amdflang and the HIP runtime into the fold: every -DDEV_HIP in here answers to him.',
    links: [{ icon: 'github', link: 'https://github.com/giacrossi' }],
  },
  {
    avatar: withBase('/avatars/andrea-di-mascio.svg'),
    name: 'Andrea di Mascio',
    title: 'Lord of the Lower Bounds',
    desc: 'Co-author of an API in which a device array starts at whatever index you ask, as Fortran intended.',
  },
  {
    avatar: withBase('/avatars/francesco-salvadore.svg'),
    name: 'Francesco Salvadore',
    title: 'Gatekeeper of the Two Backends',
    desc: 'Co-author of an API that makes OpenACC and OpenMP answer to the same dev_* call.',
  },
]
</script>

## Quick start

Build the library and run the tests on the host, or pull FUNDAL into your own project.

::: code-group

```bash [Build and test]
git clone https://github.com/szaghi/FUNDAL && cd FUNDAL
fobis build --mode fundal-lib-gnu                             # build/fobis-lib-gnu/libfundal.a, compile-time CPU mode
fobis build --mode fundal-test-oac-gnu && bash scripts/run_tests.sh   # 22 tests, gfortran + OpenACC on the host, as the CI
```

```bash [One-line install]
# the latest release into ~/.local; --help lists the options (build system, compiler, prefix)
curl -fsSL https://github.com/szaghi/FUNDAL/releases/latest/download/install.sh | bash
```

```ini [FoBiS dependency]
# fobos of your project; then fobis fetch, and the macros and src/lib in your build mode (Installation)
[dependencies]
deps_dir = src/third_party
FUNDAL   = https://github.com/szaghi/FUNDAL :: branch=main
```

```toml [fpm dependency]
# fpm.toml of your project
[dependencies]
FUNDAL = { git = "https://github.com/szaghi/FUNDAL", branch = "main" }
```

:::

A whole FUNDAL program: it allocates an array on the device, copies data to it, runs a kernel there and copies the
result back.

<<< @/examples/snippets/quickstart.F90{fortran}

Built with gfortran and OpenACC, as every example of this documentation (see [Installation](/guide/install)), it prints:

<<< @/examples/output/quickstart.txt{text}

The two directives before the loop are the OpenACC and the OpenMP form of the same kernel: the compiler reads only the
one of the backend it is building for, and `DEVICEVAR`/`DEVICEPTR`/`OMPLOOP` come from `fundal.H`. Every code sample of
this documentation is part of a program that is compiled and run to produce the output shown.

Learn FUNDAL step by step in the [tutorial](/guide/tutorial/), find short answers in the [cookbook](/cookbook/), look up
every argument in the [reference](/reference/); the [installation page](/guide/install) has the installer's options,
the build modes, make, CMake and the compilers. Upgrading from an older release? Read [Upgrading](/project/upgrading).

## Gallery

What the examples of the tutorial and the cookbook print, run on the host with gfortran and the OpenACC backend:
`scripts/gallery.sh` runs them through `scripts/docs_examples.sh` and renders these windows from their outputs.

<div class="fundal-gallery">

<figure>

[![Three kernels of the cookbook run on the host: a collapsed nested loop, a sum and max reduction, a Jacobi solver converged in 864 iterations](/gallery/kernels.svg){.light-only}![Three kernels of the cookbook run on the host: a collapsed nested loop, a sum and max reduction, a Jacobi solver converged in 864 iterations](/gallery/kernels-dark.svg){.dark-only}](/cookbook/kernels)

<figcaption>

**[Portable kernels](/cookbook/kernels)**: a nested loop, a reduction and a Jacobi solver, each one loop carrying both
directives.

</figcaption>
</figure>

<figure>

[![The allocation registry at work: a leaked buffer reported with its label, a double free refused with error 103, a free on the wrong device refused with error 104](/gallery/registry.svg){.light-only}![The allocation registry at work: a leaked buffer reported with its label, a double free refused with error 103, a free on the wrong device refused with error 104](/gallery/registry-dark.svg){.dark-only}](/cookbook/debugging)

<figcaption>

**[Allocation registry](/cookbook/debugging)**: a leaked buffer found with its label, a double free and a free on the
wrong device refused.

</figcaption>
</figure>

<figure>

[![Two MPI ranks: each gets a device of its node from its local rank, then a global sum of device results](/gallery/mpi.svg){.light-only}![Two MPI ranks: each gets a device of its node from its local rank, then a global sum of device results](/gallery/mpi-dark.svg){.dark-only}](/cookbook/mpi)

<figcaption>

**[Several devices with MPI](/cookbook/mpi)**: each rank gets a device of its node from its local rank; a global sum
of device results.

</figcaption>
</figure>

<figure>

[![Device arrays with custom bounds and an initial value, a host array copied with its bounds kept, a transposed copy back](/gallery/memory.svg){.light-only}![Device arrays with custom bounds and an initial value, a host array copied with its bounds kept, a transposed copy back](/gallery/memory-dark.svg){.dark-only}](/cookbook/memory)

<figcaption>

**[Device memory](/cookbook/memory)**: custom bounds and an initial value, a copy that keeps the host bounds, a
transposed copy back.

</figcaption>
</figure>

<figure>

[![The heat solver's array with bounds 0:5, refined to 0:9, and the bounds each allocate-and-copy call gives](/gallery/bounds.svg){.light-only}![The heat solver's array with bounds 0:5, refined to 0:9, and the bounds each allocate-and-copy call gives](/gallery/bounds-dark.svg){.dark-only}](/guide/tutorial/02-bounds-resizing)

<figcaption>

**[Bounds, resizing, copies](/guide/tutorial/02-bounds-resizing)**: a device array resized, and the bounds each
allocate-and-copy call gives.

</figcaption>
</figure>

<figure>

[![Production runs: a run that requires a device stops on a host without one; a double free stops the run with error 103](/gallery/production.svg){.light-only}![Production runs: a run that requires a device stops on a host without one; a double free stops the run with error 103](/gallery/production-dark.svg){.dark-only}](/guide/tutorial/07-production)

<figcaption>

**[Production runs](/guide/tutorial/07-production)**: no silent host fallback, and a double free that stops the run.

</figcaption>
</figure>

</div>

## Authors

<VPTeamMembers size="medium" :members="authors" />

Contributions are welcome: see [Contributing](/guide/contributing).

## License

FUNDAL is available under your choice of license.

| License | SPDX | File |
|---|---|---|
| GNU General Public License v3 | `GPL-3.0-or-later` | [LICENSE.gpl3.md](https://github.com/szaghi/FUNDAL/blob/main/LICENSE.gpl3.md) |
| BSD 2-Clause | `BSD-2-Clause` | [LICENSE.bsd-2.md](https://github.com/szaghi/FUNDAL/blob/main/LICENSE.bsd-2.md) |
| BSD 3-Clause | `BSD-3-Clause` | [LICENSE.bsd-3.md](https://github.com/szaghi/FUNDAL/blob/main/LICENSE.bsd-3.md) |
| MIT | `MIT` | [LICENSE.mit.md](https://github.com/szaghi/FUNDAL/blob/main/LICENSE.mit.md) |

© [Stefano Zaghi](https://github.com/szaghi)

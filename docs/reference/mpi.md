---
title: MPI
---

# MPI

FUNDAL does not use MPI: the library has no MPI handler and does not need the MPI wrapper to build. A multi-device MPI
program initializes MPI itself, with bare MPI calls or with its own handler (for example
[HERALD](https://github.com/szaghi/HERALD)), and gives [`dev_init`](./devices#dev-init) the rank of the process among
the ranks of its node:

<<< @/examples/snippets/mpi-init.F90{fortran}

| Step | Call | Why |
|---|---|---|
| node communicator | `MPI_COMM_SPLIT_TYPE(MPI_COMM_WORLD, MPI_COMM_TYPE_SHARED, 0, MPI_INFO_NULL, node_comm, ierr)` | groups the ranks that share a node, hence its devices |
| local rank | `MPI_COMM_RANK(node_comm, node_rank, ierr)` | the rank among them |
| device | `dev_init(local_rank=node_rank)` | selects the device `mod(node_rank, devs_number)` and sets the [global variables](./globals) |

`dev_init` takes the same `require_device` and `ierr` as in a serial program: with `require_device=.true.` and no
`ierr`, a rank without a device stops alone (`error stop`); pass `ierr` and call `MPI_ABORT` to stop every rank.

Device buffers can be passed to MPI only with a GPU-aware MPI library; staging through host buffers works with every MPI
(see [the halo exchange](/cookbook/mpi#exchange-a-halo-through-host-buffers)).

::: info Removed after 2.2.1
Up to 2.2.1, FUNDAL had an MPI handler, `mpih_object` in the module `fundal_mpih_object`, and the global
`local_comm`. See [Upgrading](/project/upgrading) for the replacement of
`mpih%initialize(do_mpi_init=.true., do_device_init=.true.)`.
:::

---
title: 6. Several devices with MPI
---

# 6. Several devices with MPI

A node often has several GPUs, and a cluster many nodes. The usual layout is one MPI rank per device: the domain is split
among the ranks, each rank advances its part on its device, and neighbouring ranks exchange the cells next to their
boundary (the **halo**) at each step. FUNDAL does not use MPI itself: the program initializes MPI, with bare MPI calls
as here or with its own MPI handler (for example [HERALD](https://github.com/szaghi/HERALD)), and tells FUNDAL which
rank of its node it is:

<<< @/examples/snippets/heat_6-init.F90{fortran}

`MPI_COMM_SPLIT_TYPE(..., MPI_COMM_TYPE_SHARED, ...)` groups the ranks that share a node, and the rank in that
communicator is the local rank that `dev_init(local_rank=...)` needs, so that the ranks of a node take the devices
`mod(local_rank, devs_number)`. The 15 cells are split into contiguous blocks, and the neighbours at the physical
boundaries are `MPI_PROC_NULL`. The program is compiled with the MPI wrapper (`mpif90`); FUNDAL itself can be built with
or without it.

Each rank allocates only its cells and their two ghost cells, with the global indexes as bounds, so the kernel and the
initial condition keep the indexing of the serial code:

<<< @/examples/snippets/heat_6-alloc.F90{fortran}

## The halo exchange

Before each step, each rank sends its first and last cells to its neighbours and receives their values into its ghost
cells. MPI cannot read device memory here, so the values go through host buffers:

<<< @/examples/snippets/heat_6-halo.F90{fortran}

The copies take array sections of the device pointer: a section is contiguous here, and only contiguous arrays may be
copied. `MPI_SENDRECV` pairs every send with a receive, so no rank waits for another, and a transfer to or from
`MPI_PROC_NULL` does nothing: the physical ghost cells keep the boundary value 0 set by `init_value`.

## Gathering the result

Only rank 0 prints, after collecting the whole field (each rank contributes its cells, zero elsewhere, so a sum
reassembles it):

<<< @/examples/snippets/heat_6-gather.F90{fortran}

<<< @/examples/output/heat_6.txt{text}

The same temperature as the serial chapters: the domain decomposition is exact.

::: warning MPI and device memory
Passing a device pointer to MPI works only with a GPU-aware MPI library and the device address of the buffer; staging
through host buffers, as here, works with every MPI. On a node, each rank must use its own device: initialize through
`dev_init(local_rank=...)`, with the rank in the node communicator, not by setting `mydev` by hand, so that the host
fallback and the device count are checked.
:::

::: tip What you learned
The node communicator and `dev_init(local_rank=...)`: one device per rank from the local rank, global bounds per rank, a
halo exchange through host buffers, gathering before printing.
Reference: [MPI](/reference/mpi), [dev_init](/reference/devices#dev-init).
:::

Next: [7. Production runs](./07-production).

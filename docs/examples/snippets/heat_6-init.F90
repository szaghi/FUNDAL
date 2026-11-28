call MPI_INIT(ierr)
call MPI_COMM_RANK(MPI_COMM_WORLD, myrank, ierr)
call MPI_COMM_SIZE(MPI_COMM_WORLD, procs, ierr)
! one device per rank: split the ranks of this node, then give dev_init the rank among them
call MPI_COMM_SPLIT_TYPE(MPI_COMM_WORLD, MPI_COMM_TYPE_SHARED, 0, MPI_INFO_NULL, node_comm, ierr)
call MPI_COMM_RANK(node_comm, node_rank, ierr)
call dev_init(local_rank=node_rank) ! the device mod(node_rank, devs_number)
first = myrank * n / procs + 1      ! this rank owns the cells first:last
last  = (myrank + 1) * n / procs
left  = myrank - 1 ; if (myrank == 0) left = MPI_PROC_NULL
right = myrank + 1 ; if (myrank == procs - 1) right = MPI_PROC_NULL

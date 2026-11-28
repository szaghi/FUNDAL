mine = [myrank, node_rank, mydev] ! dev_init chose mydev = mod(node_rank, devs_number)
allocate(table(3,0:procs_number-1))
call MPI_GATHER(mine, 3, MPI_INTEGER, table, 3, MPI_INTEGER, 0, MPI_COMM_WORLD, ierr)
if (myrank == 0) then
   do p=0, procs_number - 1
      print '(A,I0,A,I0,A,I0)', 'rank ', table(1,p), ': local rank ', table(2,p), ', device ', table(3,p)
   enddo
endif

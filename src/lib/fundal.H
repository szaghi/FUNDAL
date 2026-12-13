/* cpp macros to setup backends */
#if defined DEV_OAC
#   define DEVMODULE openacc
#   if defined COMPILER_NVF
#      define DEVICEVAR deviceptr
#   elif defined COMPILER_GNU
#      define DEVICEVAR present
#   endif
#elif defined DEV_OMP
#   define DEVMODULE omp_lib
#   if defined COMPILER_NVF
/*    nvfortran (26.9) has no has_device_addr: is_device_ptr, valid on a local pointer or an array dummy, not on a
      pointer dummy (szaghi/FUNDAL#13) */
#      define DEVICEPTR is_device_ptr
#   else
#      define DEVICEPTR has_device_addr
#   endif
#   define OMPLOOP target teams distribute parallel do
#else
#   define DEVMODULE omp_lib
#   define DEVICEVAR shared
#   define DEVICEPTR shared
#   define OMPLOOP parallel do
#endif

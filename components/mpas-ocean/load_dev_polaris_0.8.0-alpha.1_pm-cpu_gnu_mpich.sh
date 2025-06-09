export POLARIS_BRANCH="/global/u2/k/kuyeda/repos/polaris"
export POLARIS_VERSION="0.8.0-alpha.1"

version_file="${POLARIS_BRANCH}/polaris/version.py"
code_version=$(cat $version_file)
if [[ "$code_version" != *"$POLARIS_VERSION"* ]]; then

echo "This load script is for a different version of polaris:"
echo "__version__ = '$POLARIS_VERSION'"
echo ""
echo "Your code is version:"
echo "$code_version"
echo ""
echo "You need to run ./configure_polaris_envs.py to update your conda "
echo "environment and load script."

else
# the right polaris version

echo Loading conda environment
source /pscratch/sd/k/kuyeda/miniforge3/etc/profile.d/conda.sh
conda activate dev_polaris_0.8.0-alpha.1
echo Done.
echo

if [[ -z "${NO_POLARIS_REINSTALL}" && -f "./pyproject.toml" && \
-d "polaris" ]]; then
# safe to assume we're in the polaris repo
# update the polaris installation to point here
mkdir -p deploy_tmp/logs
echo Reinstalling polaris package in edit mode...
python -m pip install --no-deps --no-build-isolation -e . \
&> deploy_tmp/logs/install_polaris.log
echo Done.
echo
fi

echo Loading Spack environment...
source /global/cfs/cdirs/e3sm/software/polaris/pm-cpu/spack/dev_polaris_0_8_0_gnu_mpich/share/spack/setup-env.sh
spack env activate dev_polaris_0_8_0_gnu_mpich
module rm cpe \
cray-hdf5-parallel \
cray-netcdf-hdf5parallel \
cray-parallel-netcdf \
PrgEnv-gnu \
PrgEnv-intel \
PrgEnv-nvidia \
PrgEnv-cray \
PrgEnv-aocc \
gcc-native \
intel \
intel-oneapi \
cudatoolkit \
climate-utils \
cray-libsci \
matlab \
craype-accel-nvidia80 \
craype-accel-host \
perftools-base \
perftools \
darshan \
cray-mpich &> /dev/null

module load PrgEnv-gnu/8.5.0 \
gcc-native/12.3 \
cray-libsci/23.12.5 \
craype-accel-host \
craype/2.7.30 \
libfabric/1.20.1 \
cray-mpich/8.1.28 \
cmake/3.24.3
module load cray-hdf5-parallel/1.12.2.9 \
cray-netcdf-hdf5parallel/4.9.0.9 \
cray-parallel-netcdf/1.12.3.9
export NETCDF_PATH=$CRAY_NETCDF_HDF5PARALLEL_PREFIX
export NETCDF_C_PATH=$CRAY_NETCDF_HDF5PARALLEL_PREFIX
export NETCDF_FORTRAN_PATH=$CRAY_NETCDF_HDF5PARALLEL_PREFIX
export PNETCDF_PATH=$CRAY_PARALLEL_NETCDF_PREFIX
export MPICH_ENV_DISPLAY=1
export MPICH_VERSION_DISPLAY=1
export MPICH_MPIIO_DVS_MAXNODES=1
## purposefully omitting OMP variables that cause trouble in ESMF
# export OMP_STACKSIZE=128M
# export OMP_PROC_BIND=spread
# export OMP_PLACES=threads
export HDF5_USE_FILE_LOCKING=FALSE
## Not needed
# export PERL5LIB=/global/cfs/cdirs/e3sm/perl/lib/perl5-only-switch
export FI_MR_CACHE_MONITOR=kdreg2

if [ -z "${NERSC_HOST:-}" ]; then
# happens when building spack environment
export NERSC_HOST="perlmutter"
fi
export MPICH_COLL_SYNC=MPI_Bcast
export GATOR_INITIAL_MB=4000MB
export BLA_VENDOR=Generic
echo Done.
echo

export POLARIS_COMPILER=gnu
export POLARIS_MPI=mpich
export MPAS_EXTERNAL_LIBS=""
export NETCDF=${CRAY_NETCDF_HDF5PARALLEL_PREFIX}
export NETCDFF=${CRAY_NETCDF_HDF5PARALLEL_PREFIX}
export PNETCDF=${CRAY_PARALLEL_NETCDF_PREFIX}
export PIO=/global/cfs/cdirs/e3sm/software/polaris/pm-cpu/spack/dev_polaris_0_8_0_gnu_mpich/var/spack/environments/dev_polaris_0_8_0_gnu_mpich/.spack-env/view
export METIS_ROOT=/global/cfs/cdirs/e3sm/software/polaris/pm-cpu/spack/dev_polaris_0_8_0_gnu_mpich/var/spack/environments/dev_polaris_0_8_0_gnu_mpich/.spack-env/view
export PARMETIS_ROOT=/global/cfs/cdirs/e3sm/software/polaris/pm-cpu/spack/dev_polaris_0_8_0_gnu_mpich/var/spack/environments/dev_polaris_0_8_0_gnu_mpich/.spack-env/view
export PATH="/global/cfs/cdirs/e3sm/software/polaris/pm-cpu/spack/dev_polaris_soft_0_8_0/var/spack/environments/dev_polaris_soft_0_8_0/.spack-env/view/bin:$PATH"

export USE_PIO2=true
export OPENMP=true
export HDF5_USE_FILE_LOCKING=FALSE
export LOAD_POLARIS_ENV=/global/u2/k/kuyeda/repos/polaris/load_dev_polaris_0.8.0-alpha.1_pm-cpu_gnu_mpich.sh
export POLARIS_MACHINE=pm-cpu

# the right polaris version
fi

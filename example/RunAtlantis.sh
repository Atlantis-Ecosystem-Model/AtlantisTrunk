#!/bin/bash
# Entry point for the Docker image (see the Dockerfile in the repository
# root). The model folder is mounted at /app/model. Line endings are
# converted first, as files edited on Windows can stop Atlantis reading
# them.

cd /app/model
find /app/model -type f \( -name "*.prm" -o -name "*.csv" -o -name "*.ts" \) -print0 | xargs -0 dos2unix

atlantisMerged -i INIT_VMPA_Jan2015.nc 0 -o outputSETAS.nc -r VMPA_setas_run_fishing_F_Trunk.prm -f VMPA_setas_force_fish_Trunk.prm -p VMPA_setas_physics.prm -b VMPA_setas_biol_fishing_Trunk.prm -m SETas_Migrations.csv -h VMPA_setas_harvest_F_Trunk.prm -s SETasGroupsDem.csv -q SETasFisheries.csv -d outputFolder

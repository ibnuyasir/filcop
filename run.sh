set -e

echo "[SETUP] run configuration, please wait..."
if [ ! -f settings.conf ]; then
cat > settings.conf
echo "[SETUP] build settings.conf using default config"
else
echo "[SETUP] settings.conf already exists, skipping..."
fi

echo "[SETUP] compiling..."
make

echo "[SETUP] done!"
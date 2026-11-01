-- Wi-Fi signal strength from a controller's last MQTT heartbeat (M2). Nullable: unknown until
-- the controller reports it, and always unknown for ble_only controllers.
ALTER TABLE "controller" ADD COLUMN "rssi" INTEGER;

-- Hand-written: the same range the API accepts from the device.
ALTER TABLE "controller"
  ADD CONSTRAINT "controller_rssi_range" CHECK ("rssi" BETWEEN -127 AND 0);

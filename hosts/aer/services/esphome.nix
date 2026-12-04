{
  config,
  pkgs,
  ...
}: {
  # Statedir is hardcoded in the nixosmodule to `/var/lib/esphome` for some reason
  services.esphome = {
    enable = true;
    address = "127.0.0.1";
    trustedDomains = ["esphome.${config.networking.fqdn}"];
    environment.ESPHOME_USERNAME = "root";
    environmentFile = "/persist/secrets/esphome/environment";
  };

  systemd.services."esphome".path = [pkgs.cmake];

  services.traefik.routing.extraFiles."esphome".settings = {
    http.routers."esphome" = {
      service = "esphome";
      rule = "Host(`esphome.${config.networking.fqdn}`)";
      middlewares = "local-only";
    };
    http.services."esphome".loadBalancer = {
      servers = [{url = "http://${config.services.esphome.address}:${toString config.services.esphome.port}";}];
      # https://github.com/esphome/esphome/blob/dev/docker/Dockerfile#L52-L53
      #healthcheck.path = "/version";
    };
  };
}

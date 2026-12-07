{config, ...}: let
  alloy = "alloy";
  listenAddr = "127.0.0.1:12346";
in {
  services.alloy = {
    enable = true;
    extraFlags = [
      "--server.http.listen-addr=${listenAddr}"
      "--disable-reporting"
    ];
  };

  # For reference, see https://grafana.com/docs/alloy/latest/collect/
  environment.etc."alloy/config.alloy".text = ''
    prometheus.exporter.self "metamonitor" {
    }
    prometheus.scrape "metamonitoring" {
      targets    = prometheus.exporter.self.metamonitor.targets
      forward_to = [prometheus.remote_write.mimir.receiver]
    }
    prometheus.remote_write "mimir" {
      endpoint {
        url = "https://mimir.${config.networking.fqdn}/api/v1/push"
      }
    }
  '';

  # Many thanks to
  # https://www.claudiokuenzler.com/blog/1462/how-to-scrape-node-exporter-metrics-grafana-alloy
  # and
  # https://www.claudiokuenzler.com/blog/1474/how-to-retrieve-metrics-all-processes-grafana-alloy
  # See https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.exporter.unix
  # for node_exporter reference
  environment.etc."alloy/unix.alloy".text = ''
    prometheus.exporter.unix "localhost" {
      include_exporter_metrics = true
      enable_collectors = [
        "systemd",
        "processes",
      ]
    }
    prometheus.scrape "node" {
      targets    = prometheus.exporter.unix.localhost.targets
      forward_to = [prometheus.remote_write.mimir.receiver]
    }
  '';

  environment.etc."alloy/journal.alloy".text = ''
    loki.source.journal "syslog" {
      relabel_rules = loki.relabel.journal.rules
      forward_to    = [loki.write.logging.receiver]
      max_age       = "12h"
      labels        = {
        job  = "systemd-journal",
        host = constants.hostname,
      }
    }

    loki.relabel "journal" {
      forward_to = []
      
      rule {
        source_labels = ["__journal__systemd_unit"]
        target_label  = "unit"
      }
    }

    loki.write "logging" {
      endpoint {
        url = "https://loki.${config.networking.fqdn}/loki/api/v1/push"
      }
    }
  '';

  systemd.services."alloy".serviceConfig = {
    ReadWritePaths = [
      "/run/dbus/system_bus_socket"
    ];
    SupplementaryGroups = [
      "adm"
      "systemd-journal"
    ];
  };

  # Proxy the alloy debug UI (?) through traefik
  services.traefik.routing.extraFiles = {
    "${alloy}".settings = {
      http.routers."${alloy}" = {
        rule = "Host(`${alloy}.${config.networking.fqdn}`)";
        service = "${alloy}";
        middlewares = "local-only";
      };
      http.services."${alloy}".loadbalancer.servers = [{url = "http://${listenAddr}";}];
    };
  };
}

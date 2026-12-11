# Strict DNS-over-TLS to Cloudflare. Domains = ["~."] sends every lookup, VPN split DNS
# included, through these servers instead of the DHCP ones.
_: {
  # :: SERVICES {
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [
        "1.1.1.1#cloudflare-dns.com"
        "1.0.0.1#cloudflare-dns.com"
        "2606:4700:4700::1111#cloudflare-dns.com"
        "2606:4700:4700::1001#cloudflare-dns.com"
      ];
      DNSOverTLS = true;
      Domains = ["~."];
    };
  };
  # :: }
}

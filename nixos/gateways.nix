{
  services.dualGateway = {
    targets = [
      { name = "NOVA9SE"; port = 18580; }
      { name = "UM750L"; port = 18581; }
      { name = "EM680"; port = 18582; }
    ];

    lanSubnets = [ "10.42.0.0/24" "192.168.43.0/24" ];
  };
}

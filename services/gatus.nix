{ ... }:

{
  services.gatus = {
    enable = true;

    settings = {
      web.port = 8080;

      storage = {
        type = "sqlite";
	path = "/var/lib/gatus/data.db";
      };

      endpoints = [
        {
	  name = "Vaultwarden";
	  group = "Services";
	  url = "http://127.0.0.1:8222/vaultwarden/alive";
	  interval = "30s";

	  conditions = [
	    "[STATUS] == 200"
	    "[RESPONSE_TIME] < 1000"
	  ];
	}

        {
	  name = "dufs";
	  group = "Services";
	  url = "http://127.0.0.1:5000/dufs/share/";
	  interval = "30s";

	  conditions = [
	    "[STATUS] == 200"
	    "[RESPONSE_TIME] < 1000"
	  ];
	}
      ];
    };
  };
}

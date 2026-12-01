cameraDefinitions:
{
  component = "oh-layout-page";
  config = {
    label = "CCTV";
    sidebar = true;
  };
  slots.default = map (camera: {
    component = "oh-block";
    config.title = camera.name;
    slots.default = [
      {
        component = "oh-grid-row";
        slots.default = [
          {
            component = "oh-grid-col";
            config.width = "100";
            slots.default = [
              {
                component = "oh-video-card";
                config = {
                  title = "Live view";
                  item = "${camera.itemPrefix}_Stream";
                  startMuted = true;
                };
              }
              {
                component = "oh-label-card";
                config = {
                  title = "Motion";
                  item = "${camera.itemPrefix}_Motion";
                };
              }
            ];
          }
        ];
      }
    ];
  }) cameraDefinitions;
}

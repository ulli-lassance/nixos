{
  flake.modules.nixos.microphone-filter =
    { pkgs, ... }:
    let
      peaking = freq: gain: q: {
        type = "bq_peaking";
        inherit freq gain q;
      };
    in
    {
      services.pipewire = {
        extraLadspaPackages = [
          pkgs.rnnoise-plugin.ladspa
          pkgs.ladspaPlugins
        ];
        extraConfig.pipewire."90-microphone"."context.modules" = [
          {
            name = "libpipewire-module-filter-chain";
            flags = [ "nofail" ];
            args = {
              "node.description" = "Processed Mic";
              "media.name" = "Processed Mic";
              "audio.rate" = 48000;
              "filter.graph" = {
                nodes = [
                  {
                    type = "builtin";
                    name = "eq";
                    label = "param_eq";
                    config.filters = [
                      # Bass and rumble reduction.
                      {
                        type = "bq_highpass";
                        freq = 90;
                        gain = 0;
                        q = 0.7;
                      }

                      # Reduce vocal weight and chestiness.
                      (peaking 140 (-2) 3)
                      (peaking 190 (-4) 3)
                      (peaking 270 (-4) 3)
                      (peaking 380 (-3) 3)
                      (peaking 540 (-1) 3)
                      (peaking 760 (-1) 3)

                      # Presence and articulation.
                      (peaking 2200 2.5 3)
                      (peaking 3000 2.5 3)
                      (peaking 4300 2.5 3)

                      # Brightness and air.
                      (peaking 6000 1 3)
                      (peaking 8500 1 3)
                      (peaking 12000 2 2)
                    ];
                  }
                  {
                    type = "ladspa";
                    name = "rnnoise";
                    plugin = "librnnoise_ladspa";
                    label = "noise_suppressor_mono";
                    control = {
                      "VAD Threshold (%)" = 50.0;
                      "VAD Grace Period (ms)" = 50.0;
                      "Retroactive VAD Grace (ms)" = 0.0;
                    };
                  }
                  {
                    type = "ladspa";
                    name = "limiter";
                    plugin = "fast_lookahead_limiter_1913";
                    label = "fastLookaheadLimiter";
                    control = {
                      "Input gain (dB)" = 0;
                      "Limit (dB)" = -6;
                      "Release time (s)" = 0.1;
                    };
                  }
                ];
                links = [
                  {
                    output = "eq:Out 1";
                    input = "rnnoise:Input";
                  }
                  # Feed both channels of the stereo limiter and keep a mono output.
                  {
                    output = "rnnoise:Output";
                    input = "limiter:Input 1";
                  }
                  {
                    output = "rnnoise:Output";
                    input = "limiter:Input 2";
                  }
                ];
                inputs = [ "eq:In 1" ];
                outputs = [ "limiter:Output 1" ];
              };
              "capture.props" = {
                "node.name" = "capture.processed_mic";
                "node.passive" = true;
                # Use the physical microphone's node.name here.
                "target.object" = "alsa_input.usb-fifine_Microphones_fifine_Microphone_REV1.0-00.analog-stereo";
                "audio.channels" = 1;
                "audio.position" = [ "MONO" ];
              };
              "playback.props" = {
                "node.name" = "processed_mic";
                "media.class" = "Audio/Source";
                "audio.channels" = 1;
                "audio.position" = [ "MONO" ];
              };
            };
          }
        ];
      };
    };
}

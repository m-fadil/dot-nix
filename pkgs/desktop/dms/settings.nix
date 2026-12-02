{
  acLockTimeout = 900;
  acMonitorTimeout = 600;
  appIdSubstitutions = [
    {
      pattern = "Spotify";
      replacement = "spotify";
      type = "exact";
    }
    {
      pattern = "beepertexts";
      replacement = "beeper";
      type = "exact";
    }
    {
      pattern = "home assistant desktop";
      replacement = "homeassistant-desktop";
      type = "exact";
    }
    {
      pattern = "com.transmissionbt.transmission";
      replacement = "transmission-gtk";
      type = "contains";
    }
    {
      pattern = "^steam_app_(d+)$";
      replacement = "steam_icon_$1";
      type = "regex";
    }
  ];
  barConfigs = [
    {
      attachToScreenEdge = false;
      autoHide = false;
      autoHideDelay = 250;
      borderColor = "primary";
      borderEnabled = true;
      borderOpacity = 1;
      borderThickness = 2;
      bottomGap = 0;
      centerWidgets = [
        "music"
        "clock"
        "weather"
      ];
      enabled = true;
      fontScale = 1;
      gothCornerRadiusOverride = false;
      gothCornerRadiusValue = 12;
      gothCornersEnabled = false;
      hoverPopouts = false;
      id = "default";
      innerPadding = 4;
      leftWidgets = [
        "launcherButton"
        "workspaceSwitcher"
        "focusedWindow"
      ];
      name = "Main Bar";
      noBackground = false;
      openOnOverview = false;
      popupGapsAuto = true;
      popupGapsManual = 4;
      position = 2;
      rightWidgets = [
        "systemTray"
        "clipboard"
        "cpuUsage"
        "memUsage"
        "notificationButton"
        "battery"
        "controlCenterButton"
      ];
      screenPreferences = [ "all" ];
      shadowIntensity = 0;
      showOnLastDisplay = true;
      spacing = 4;
      squareCorners = false;
      transparency = 1;
      visible = true;
      widgetTransparency = 1;
    }
  ];
  barElevationEnabled = false;
  batteryLockTimeout = 900;
  batteryMonitorTimeout = 600;
  builtInPluginSettings = {
    dms_clipboard_search = {
      trigger = "cb";
    };
    dms_power = {
      trigger = "pw";
    };
    dms_qr_generator = {
      trigger = "qrg";
    };
    dms_settings_search = {
      trigger = "?";
    };
  };
  clockFormat = "24h";
  configVersion = 18;
  cornerRadius = 12;
  currentThemeCategory = "dynamic";
  currentThemeName = "dynamic";
  cursorSettings = {
    dwl = {
      cursorHideTimeout = 0;
    };
    hyprland = {
      hideOnKeyPress = false;
      hideOnTouch = false;
      inactiveTimeout = 0;
    };
    niri = {
      hideAfterInactiveMs = 0;
      hideWhenTyping = false;
    };
    size = 24;
    theme = "System Default";
  };
  desktopClockCustomColor = {
    a = 1;
    b = 1;
    g = 1;
    hslHue = -1;
    hslLightness = 1;
    hslSaturation = 0;
    hsvHue = -1;
    hsvSaturation = 0;
    hsvValue = 1;
    r = 1;
    valid = true;
  };
  enableFprint = true;
  fadeToDpmsEnabled = false;
  fadeToDpmsGracePeriod = 0;
  fadeToLockEnabled = false;
  fadeToLockGracePeriod = 0;
  lockScreenPowerOffMonitorsOnLock = true;
  matugenTemplateNeovim = true;
  muxType = "zellij";
  networkPreference = "wifi";
  runningAppsCurrentWorkspace = false;
  systemMonitorCustomColor = {
    a = 1;
    b = 1;
    g = 1;
    hslHue = -1;
    hslLightness = 1;
    hslSaturation = 0;
    hsvHue = -1;
    hsvSaturation = 0;
    hsvValue = 1;
    r = 1;
    valid = true;
  };
}

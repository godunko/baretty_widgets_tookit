--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Styles;

package body uTUI.Widgets.Containers.Main_Windows is

   ----------
   -- Draw --
   ----------

   overriding procedure Draw
     (Self   : in out Main_Window;
      Canvas : in out uTUI.Canvases.Canvas'Class) is
   begin
      Canvas.Fill
        ((Top    => 0,
          Right  => 0 + Self.Width,
          Bottom => 0 + Self.Height,
          Left   => 0),
         (Foreground => uTUI.Styles.Blue,
          Background => uTUI.Styles.White,
          Fill       => LIGHT_SHADE,
          others => <>));
   end Draw;

end uTUI.Widgets.Containers.Main_Windows;
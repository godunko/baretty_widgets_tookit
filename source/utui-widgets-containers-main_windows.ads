--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Main window container widget

package uTUI.Widgets.Containers.Main_Windows
  with Pure
is

   type Main_Window is limited new Container with private;

private

   type Main_Window is limited new Container with null record;

   overriding procedure Draw
     (Self   : in out Main_Window;
      Canvas : in out uTUI.Canvases.Canvas'Class);

end uTUI.Widgets.Containers.Main_Windows;
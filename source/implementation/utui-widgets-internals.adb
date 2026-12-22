--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with uTUI.Implementation.Views_Geometry.Internals;

package body uTUI.Widgets.Internals is

   ----------------
   -- Set_Bounds --
   ----------------

   procedure Set_Bounds
     (Widget : in out uTUI.Widgets.Widget'Class;
      Bounds : uTUI.Rectangles.Rectangle) is
   begin
      uTUI.Implementation.Views_Geometry.Internals.Set_Bounds
        (View => Widget, Bounds => Bounds);
   end Set_Bounds;

end uTUI.Widgets.Internals;
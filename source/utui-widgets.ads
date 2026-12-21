--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Root type for all widgets

with uTUI.Canvases;
with uTUI.Rectangles;

package uTUI.Widgets
  with Pure  --  , No_Elaboration_Code_All
is

   type Widget is tagged limited private;

   not overriding procedure Draw
     (Self : in out Widget; C : in out uTUI.Canvases.Canvas'Class);

   not overriding procedure On_Bounds_Changed (Self : in out Widget) is null;

   procedure Set_Bounds
     (Self   : in out Widget;
      Bounds : uTUI.Rectangles.Rectangle);
   --  Set the bounds of the widget relative to parent widget.
   --
   --  XXX This subprogram is not intended for direct use by widgets. Parent
   --  widgets should call this to set the bounds of their child widgets.
   --
   --  XXX Probably be refactored to enforce proper encapsulation of widget
   --  bounds.

   function Width (Self : Widget) return uTUI.Column_Extent;

   function Height (Self : Widget) return uTUI.Row_Extent;

private

   type Widget is tagged limited record
      Bounds : uTUI.Rectangles.Rectangle;
      --  Like `Set_Bounds`, this field should not be accessed directly by
      --  widgets.
   end record;

end uTUI.Widgets;
--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with uTUI.Implementation.Views_Aggregation.Internals;
with uTUI.Implementation.Views_Geometry.Internals;

package body uTUI.Widgets.Internals is

   ---------------
   -- As_Widget --
   ---------------

   --  function As_Widget
   --    (View :
   --       in out uTUI.Implementation.Views_Aggregation.View_Aggregation'Class)
   --     return not null Widget_Access is
   --  begin
   --     return uTUI.Widgets.Widget (View)'Unchecked_Access;
   --  end As_Widget;

   ---------------
   -- As_Widget --
   ---------------

   function As_Widget
     (View : in out uTUI.Implementation.Views_Rendering.View_Renderable'Class)
      return not null Widget_Access is
   begin
      return uTUI.Widgets.Widget (View)'Unchecked_Access;
   end As_Widget;

   --  ----------------
   --  -- Get_Bounds --
   --  ----------------

   --  function Get_Bounds
   --    (Widget : uTUI.Widgets.Widget'Class) return uTUI.Rectangles.Rectangle is
   --  begin
   --     return uTUI.Implementation.Views_Geometry.Internals.Get_Bounds (Widget);
   --  end Get_Bounds;

   ----------------------
   -- Get_Displacement --
   ----------------------

   function Get_Displacement
     (Widget : uTUI.Widgets.Widget'Class) return uTUI.Vectors.Vector is
   begin
      return
        uTUI.Implementation.Views_Geometry.Internals.Get_Displacement (Widget);
   end Get_Displacement;

   ----------------
   -- Get_Extent --
   ----------------

   function Get_Extent
     (Widget : uTUI.Widgets.Widget'Class) return uTUI.Extents.Extent is
   begin
      return uTUI.Implementation.Views_Geometry.Internals.Get_Extent (Widget);
   end Get_Extent;

   ---------------
   -- Get_Shell --
   ---------------

   function Get_Shell
     (Widget : uTUI.Widgets.Widget'Class) return uTUI.Types.Shell_Access is
   begin
      return
        uTUI.Implementation.Views_Aggregation.Internals.Get_Shell (Widget);
   end Get_Shell;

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
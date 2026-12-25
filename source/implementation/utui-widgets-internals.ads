--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Internal subprograms for handling widget geometry. They are expected to be
--  used by containers and shells to update widget bounds.

pragma Restrictions (No_Elaboration_Code);

with uTUI.Extents;
with uTUI.Implementation.Views_Rendering;
with uTUI.Rectangles;
with uTUI.Vectors;

package uTUI.Widgets.Internals
  with Pure
is

   procedure Set_Bounds
     (Widget : in out uTUI.Widgets.Widget'Class;
      Bounds : uTUI.Rectangles.Rectangle)
   with Inline;

   function As_Widget
     (View : in out uTUI.Implementation.Views_Rendering.View_Renderable'Class)
      return not null Widget_Access
   with Inline;

   --  function Get_Bounds
   --    (Widget : uTUI.Widgets.Widget'Class) return uTUI.Rectangles.Rectangle
   --  with Inline;

   function Get_Displacement
     (Widget : uTUI.Widgets.Widget'Class) return uTUI.Vectors.Vector
   with Inline;
   --  Get origin of the widget relative to its parent as displacement vector.

   function Get_Extent
     (Widget : uTUI.Widgets.Widget'Class) return uTUI.Extents.Extent
   with Inline;
   --  Get size of the widget as an extent.

   function Get_Shell
     (Widget : uTUI.Widgets.Widget'Class) return uTUI.Types.Shell_Access
   with Inline;

end uTUI.Widgets.Internals;
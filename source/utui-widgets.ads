--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Root type for all widgets

private with uTUI.Canvases;

private with uTUI.Implementation.Views_Geometry;

package uTUI.Widgets
  with Pure
is

   type Widget is abstract tagged limited private;

   type Widget_Access is access all Widget'Class with Storage_Size => 0;

   --  function Width (Self : Widget'Class) return uTUI.Column_Extent;

   --  function Height (Self : Widget'Class) return uTUI.Row_Extent;

private

   type Widget is
     abstract limited new uTUI.Implementation.Views_Geometry.View_Geometry with
   record
      null;
   end record;

   not overriding procedure Draw
     (Self   : in out Widget;
      Canvas : in out uTUI.Canvases.Canvas'Class);

   overriding procedure On_Bounds_Changed (Self : in out Widget) is null;

end uTUI.Widgets;
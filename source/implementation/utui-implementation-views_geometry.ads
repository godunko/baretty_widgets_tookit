--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Private type to store view geometry information. It hides management of
--  view geometry from the public interface. Only containers and shells are
--  expected to update it.

with uTUI.Extents;
private with uTUI.Points;
with uTUI.Rectangles;

package uTUI.Implementation.Views_Geometry
  with Pure
is

   type View_Geometry is abstract tagged limited private;

   function Width (Self : View_Geometry'Class) return uTUI.Column_Extent
   with Inline;
   --  Returns the width of the view.

   function Height (Self : View_Geometry'Class) return uTUI.Row_Extent
   with Inline;
   --  Returns the height of the view.

   function Extent (Self : View_Geometry'Class) return uTUI.Extents.Extent
   with Inline;
   --  Returns the extent of the view.

   not overriding procedure On_Bounds_Changed
     (View : in out View_Geometry) is abstract;
   --  Called when the bounds of the view have changed.

private

   type View_Geometry is abstract tagged limited record
      Bounds : uTUI.Rectangles.Rectangle;
   end record;

   function Origin (Self : View_Geometry'Class) return uTUI.Points.Point
   is ((Self.Bounds.Top, Self.Bounds.Left));

end uTUI.Implementation.Views_Geometry;
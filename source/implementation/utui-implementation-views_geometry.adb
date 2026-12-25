--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package body uTUI.Implementation.Views_Geometry is

   ------------
   -- Extent --
   ------------

   function Extent (Self : View_Geometry'Class) return uTUI.Extents.Extent is
   begin
      return (Self.Height, Self.Width);
   end Extent;

   ------------
   -- Height --
   ------------

   function Height (Self : View_Geometry'Class) return uTUI.Row_Extent is
   begin
      return Self.Bounds.Bottom - Self.Bounds.Top;
   end Height;

   -----------
   -- Width --
   -----------

   function Width (Self : View_Geometry'Class) return uTUI.Column_Extent is
   begin
      return Self.Bounds.Right - Self.Bounds.Left;
   end Width;

end uTUI.Implementation.Views_Geometry;
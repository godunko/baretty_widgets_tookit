--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

package body uTUI.Implementation.Views_Geometry.Internals is

   ----------------
   -- Get_Bounds --
   ----------------

   function Get_Bounds
     (View : View_Geometry'Class) return uTUI.Rectangles.Rectangle is
   begin
      return View.Bounds;
   end Get_Bounds;

   ----------------------
   -- Get_Displacement --
   ----------------------

   function Get_Displacement
     (View : View_Geometry'Class) return uTUI.Vectors.Vector is
   begin
      return
        (uTUI.Row_Displacement (View.Bounds.Top),
         uTUI.Column_Displacement (View.Bounds.Left));
   end Get_Displacement;

   ----------------
   -- Get_Extent --
   ----------------

   function Get_Extent
     (View : View_Geometry'Class) return uTUI.Extents.Extent is
   begin
      return
        (View.Bounds.Bottom - View.Bounds.Top,
         View.Bounds.Right - View.Bounds.Left);
   end Get_Extent;

   ----------------
   -- Set_Bounds --
   ----------------

   procedure Set_Bounds
     (View   : in out View_Geometry'Class;
      Bounds : uTUI.Rectangles.Rectangle)
   is
      use type uTUI.Rectangles.Rectangle;

   begin
      if View.Bounds /= Bounds then
         View.Bounds := Bounds;

         View.On_Bounds_Changed;
      end if;
   end Set_Bounds;

end uTUI.Implementation.Views_Geometry.Internals;
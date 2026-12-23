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
--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Internal subprograms for handling view geometry. They are expected to be
--  used by containers and shells to update view bounds.

pragma Restrictions (No_Elaboration_Code);

package uTUI.Implementation.Views_Geometry.Internals
  with Pure
is

   procedure Set_Bounds
     (View   : in out View_Geometry'Class;
      Bounds : uTUI.Rectangles.Rectangle);

   function Get_Bounds
     (View : View_Geometry'Class) return uTUI.Rectangles.Rectangle;

end uTUI.Implementation.Views_Geometry.Internals;
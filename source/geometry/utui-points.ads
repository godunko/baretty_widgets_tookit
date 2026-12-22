--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with uTUI.Vectors;

package uTUI.Points
  with Pure
is

   type Point is record
      Row    : Row_Coordinate;
      Column : Column_Coordinate;
   end record;

   function "-" (Left : Point; Right : Point) return uTUI.Vectors.Vector;

private

   function "-" (Left : Point; Right : Point) return uTUI.Vectors.Vector
   is (Left.Row - Right.Row, Left.Column - Right.Column);

end uTUI.Points;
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

   function "+" (Left : Point; Right : uTUI.Vectors.Vector) return Point;

private

   function "-" (Left : Point; Right : Point) return uTUI.Vectors.Vector
   is (Left.Row - Right.Row, Left.Column - Right.Column);

   function "+" (Left : Point; Right : uTUI.Vectors.Vector) return Point
   is (Left.Row + Right.Rows, Left.Column + Right.Columns);

end uTUI.Points;
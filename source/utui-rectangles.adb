--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Points;
with uTUI.Vectors;

package body uTUI.Rectangles is

   --------------
   -- Contains --
   --------------

   function Contains
     (Self  : Rectangle;
      Point : uTUI.Points.Point) return Boolean is
   begin
      return
        Point.Row >= Self.Top and Point.Row < Self.Bottom
        and Point.Column >= Self.Left and Point.Column < Self.Right;
   end Contains;

   ------------------
   -- Intersection --
   ------------------

   function Intersection
     (A : Rectangle;
      B : Rectangle) return Rectangle is
   begin
      return Result : Rectangle :=
        (Top    => Row_Coordinate'Max (A.Top,    B.Top),
         Bottom => Row_Coordinate'Min (A.Bottom, B.Bottom),
         Left   => Column_Coordinate'Max (A.Left,   B.Left),
         Right  => Column_Coordinate'Min (A.Right,  B.Right))
      do
         if Is_Empty (Result) then
            Result := (others => <>);
         end if;
      end return;
   end Intersection;

   --------------
   -- Is_Empty --
   --------------

   function Is_Empty (Self : Rectangle) return Boolean is
   begin
      return Self.Top >= Self.Bottom or Self.Left >= Self.Right;
   end Is_Empty;

   ---------------
   -- Translate --
   ---------------

   procedure Translate
     (Self   : in out Rectangle;
      Vector : uTUI.Vectors.Vector) is
   begin
      Self.Top    := Self.Top    + Vector.Rows;
      Self.Bottom := Self.Bottom + Vector.Rows;
      Self.Left   := Self.Left   + Vector.Columns;
      Self.Right  := Self.Right  + Vector.Columns;
   end Translate;

end uTUI.Rectangles;
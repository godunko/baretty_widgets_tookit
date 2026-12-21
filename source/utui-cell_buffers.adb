--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Vectors;

package body uTUI.Cell_Buffers is

   function Index
     (Self     : Static_Cell_Buffer;
      Position : uTUI.Points.Point) return Natural_32;

   -----------
   -- Clear --
   -----------

   procedure Clear (Self : in out Static_Cell_Buffer) is
   begin
      Self.Cells := (others => <>);
   end Clear;

   ---------
   -- Get --
   ---------

   function Get
     (Self     : Static_Cell_Buffer;
      Position : uTUI.Points.Point) return Cell is
   begin
      if uTUI.Rectangles.Contains (Self.Bounds, Position) then
         return Self.Cells (Index (Self, Position));

      else
         raise Program_Error;
      end if;
   end Get;

   ----------------
   -- Get_Bounds --
   ----------------

   function Get_Bounds
     (Self : Static_Cell_Buffer) return uTUI.Rectangles.Rectangle is
   begin
      return Self.Bounds;
   end Get_Bounds;

   ----------------
   -- Get_Origin --
   ----------------

   function Get_Origin (Self : Static_Cell_Buffer) return uTUI.Points.Point is
   begin
      return (Self.Bounds.Top, Self.Bounds.Left);
   end Get_Origin;

   -----------
   -- Index --
   -----------

   function Index
     (Self     : Static_Cell_Buffer;
      Position : uTUI.Points.Point) return Natural_32
   is
      use type uTUI.Points.Point;

      V : constant uTUI.Vectors.Vector := Position - Get_Origin (Self);

   begin
      return Integer_32 (V.Rows) * Self.Stride + Integer_32 (V.Columns) + 1;
   end Index;

   ---------
   -- Set --
   ---------

   procedure Set
     (Self     : in out Static_Cell_Buffer;
      Position : uTUI.Points.Point;
      Value    : Cell) is
   begin
      if uTUI.Rectangles.Contains (Self.Bounds, Position) then
         Self.Cells (Index (Self, Position)) := Value;

      else
         raise Program_Error;
      end if;
   end Set;

   ----------------
   -- Set_Origin --
   ----------------

   procedure Set_Origin
     (Self : in out Static_Cell_Buffer;
      To   : uTUI.Points.Point)
   is
      use type uTUI.Points.Point;

      Offset : constant uTUI.Vectors.Vector := To - Get_Origin (Self);

   begin
      uTUI.Rectangles.Translate (Self.Bounds, Offset);
   end Set_Origin;

   ---------------
   -- Set_Width --
   ---------------

   procedure Set_Width
     (Self : in out Static_Cell_Buffer;
      To   : Column_Extent) is
   begin
      Self.Stride := Natural_32 (To);
      Self.Bounds.Right := Self.Bounds.Left + To;
      Self.Bounds.Bottom :=
        Self.Bounds.Top + Row_Extent (Self.Capacity / Self.Stride);
   end Set_Width;

end uTUI.Cell_Buffers;

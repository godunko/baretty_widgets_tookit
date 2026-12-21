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

   ------------------
   -- Durty_Bounds --
   ------------------

   function Durty_Bounds
     (Self : Static_Cell_Buffer) return uTUI.Rectangles.Rectangle
   is
      Found_Row    : Boolean := False;
      Found_Column : Boolean := False;

   begin
      return Result : uTUI.Rectangles.Rectangle := (0, 0, 0, 0) do
         for Row in Self.Durty_Rows'Range loop
            if Self.Durty_Rows (Row) then
               if not Found_Row then
                  Result.Top := Self.Bounds.Top + Row;
                  Found_Row := True;
               end if;

               Result.Bottom := Self.Bounds.Top + Row + 1;
            end if;
         end loop;

         for Column in Self.Durty_Columns'Range loop
            if Self.Durty_Columns (Column) then
               if not Found_Column then
                  Result.Left := Self.Bounds.Left + Column;
                  Found_Column := True;
               end if;

               Result.Right := Self.Bounds.Left + Column + 1;
            end if;
         end loop;

         if not Found_Row or not Found_Column then
            Result := (0, 0, 0, 0);
         end if;
      end return;
   end Durty_Bounds;

   -----------
   -- Clear --
   -----------

   procedure Clear (Self : in out Static_Cell_Buffer) is
   begin
      Self.Cells         := (others => <>);
      Self.Durty_Rows    := (others => False);
      Self.Durty_Columns := (others => False);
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
         return (others => <>);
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
      return Integer_32 (V.Rows) * Self.Stride + Integer_32 (V.Columns);
   end Index;

   -------------
   -- Indices --
   -------------

   procedure Indices
     (Self     : Static_Cell_Buffer;
      Position : uTUI.Points.Point;
      Cell     : out Natural_32;
      Row      : out Row_Extent;
      Column   : out Column_Extent)
   is
      use type uTUI.Points.Point;

      V : constant uTUI.Vectors.Vector := Position - Get_Origin (Self);

   begin
      Row    := V.Rows;
      Column := V.Columns;
      Cell   := Integer_32 (V.Rows) * Self.Stride + Integer_32 (V.Columns);
   end Indices;

   ------------------
   -- Query_Extent --
   ------------------

   procedure Query_Extent
     (Self          : Static_Cell_Buffer;
      Desired_Width : Column_Extent;
      Rows          : out Row_Extent;
      Columns       : out Column_Extent) is
   begin
      if Desired_Width = 0 then
         Rows    := 0;
         Columns := 0;

      else
         Columns :=
           Column_Extent'Min
             (Desired_Width,
              Column_Extent'Min
                (Self.Columns_Capacity, Column_Extent (Self.Cells_Capacity)));
         Rows :=
           Row_Extent'Min
             (Self.Rows_Capacity,
              Row_Extent (Self.Cells_Capacity / Integer_32 (Columns)));
      end if;
   end Query_Extent;

   ---------
   -- Set --
   ---------

   procedure Set
     (Self     : in out Static_Cell_Buffer;
      Position : uTUI.Points.Point;
      Value    : Cell)
   is
      Cell   : Natural_32;
      Row    : Row_Extent;
      Column : Column_Extent;

   begin
      if uTUI.Rectangles.Contains (Self.Bounds, Position) then
         Indices (Self, Position, Cell, Row, Column);
         Self.Cells (Cell)           := Value;
         Self.Durty_Rows (Row)       := True;
         Self.Durty_Columns (Column) := True;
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
        Self.Bounds.Top + Row_Extent (Self.Cells_Capacity / Self.Stride);
   end Set_Width;

end uTUI.Cell_Buffers;

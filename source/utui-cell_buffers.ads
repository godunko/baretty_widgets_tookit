--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  pragma Restrictions (No_Elaboration_Code);

with uTUI.Points;
with uTUI.Rectangles;
with uTUI.Styles;

package uTUI.Cell_Buffers
  with Pure  --, No_Elaboration_Code_All
is

   SPACE : constant uTUI.Code_Point := 16#20#;

   type Cell is record
      Style          : uTUI.Styles.Cell_Style;
      Code           : uTUI.Code_Point      := SPACE;
      Durty          : Boolean              := False;
      Reserved_46_47 : A0B.Types.Reserved_2 := A0B.Types.Zero;
   end record with Size => 48;

   for Cell use record
      Style          at 0 range 0 .. 23;
      Code           at 0 range 24 .. 44;
      Durty          at 0 range 45 .. 45;
      Reserved_46_47 at 0 range 46 .. 47;
   end record;

   type Static_Cell_Buffer
     (Cells_Capacity   : Positive_32;
      Rows_Capacity    : Row_Extent;
      Columns_Capacity : Column_Extent) is tagged private;

   function Get_Bounds
     (Self : Static_Cell_Buffer) return uTUI.Rectangles.Rectangle;

   procedure Set_Width (Self : in out Static_Cell_Buffer; To : Column_Extent);

   function Get_Origin (Self : Static_Cell_Buffer) return uTUI.Points.Point;

   procedure Set_Origin
     (Self : in out Static_Cell_Buffer;
      To   : uTUI.Points.Point);

   function Get
     (Self     : Static_Cell_Buffer;
      Position : uTUI.Points.Point) return Cell;

   procedure Set
     (Self     : in out Static_Cell_Buffer;
      Position : uTUI.Points.Point;
      Value    : Cell);

   procedure Clear (Self : in out Static_Cell_Buffer);

   function Durty_Bounds
     (Self : Static_Cell_Buffer) return uTUI.Rectangles.Rectangle;

   procedure Query_Extent
     (Self          : Static_Cell_Buffer;
      Desired_Width : Column_Extent;
      Rows          : out Row_Extent;
      Columns       : out Column_Extent);

private

   type Cell_Array is array (Natural_32 range <>) of Cell;

   type Row_Durty_Arrays is array (Row_Extent range <>) of Boolean
     with Component_Size => 1, Default_Component_Value => False;

   type Column_Durty_Arrays is array (Column_Extent range <>) of Boolean
     with Component_Size => 1, Default_Component_Value => False;

   type Static_Cell_Buffer
     (Cells_Capacity   : Positive_32;
      Rows_Capacity    : Row_Extent;
      Columns_Capacity : Column_Extent)
   is tagged record
      Bounds        : uTUI.Rectangles.Rectangle;
      Stride        : Natural_32;
      Cells         : Cell_Array (0 .. Cells_Capacity);
      Durty_Rows    : Row_Durty_Arrays (0 .. Rows_Capacity);
      Durty_Columns : Column_Durty_Arrays (0 .. Columns_Capacity);
   end record;

end uTUI.Cell_Buffers;

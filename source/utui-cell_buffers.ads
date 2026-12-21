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
      Reserved_45_47 : A0B.Types.Reserved_3 := A0B.Types.Zero;
   end record with Size => 48;

   for Cell use record
      Style          at 0 range 0 .. 23;
      Code           at 0 range 24 .. 44;
      Reserved_45_47 at 0 range 45 .. 47;
   end record;

   type Cell_Array is array (Positive_32 range <>) of Cell;

   type Static_Cell_Buffer (Capacity : Positive_32) is tagged private;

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

private

   type Static_Cell_Buffer (Capacity : Positive_32) is tagged record
      Cells  : Cell_Array (1 .. Capacity);
      Bounds : uTUI.Rectangles.Rectangle;
      Stride : Natural_32;
      --  Origin       : uTUI.Points.Point;
      --  Width        : Column_Extent;
      --  Height       : Row_Extent;
   end record;

end uTUI.Cell_Buffers;

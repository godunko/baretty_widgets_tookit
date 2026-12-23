--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;
pragma Restrictions (No_Elaboration_Code);

with uTUI.Rectangles;
with uTUI.Styles.ANSI;

package body uTUI.Implementation.ANSI_Output_Encoders is

   procedure Encode
     (Item    : uTUI.Code_Point;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32);

   ------------
   -- Append --
   ------------

   procedure Append
     (Item    : uTUI.Code_Unit;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32) is
   begin
      Last           := @ + 1;
      Encoded (Last) := Item;
   end Append;

   ------------
   -- Encode --
   ------------

   procedure Encode
     (Item    : uTUI.Code_Point;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32)
   is
      use type A0B.Types.Unsigned_32;

      Code : constant A0B.Types.Unsigned_32 := A0B.Types.Unsigned_32 (Item);

   begin
      if Code in 16#D800# .. 16#DFFF# then
         raise Constraint_Error with "Surrogate is not a Unicode scalar value";

      elsif Code <= 16#7F# then
         Append (uTUI.Code_Unit (Code), Encoded, Last);

      elsif Code <= 16#7FF# then
         Append (uTUI.Code_Unit (16#C0# + Code / 64), Encoded, Last);
         Append (uTUI.Code_Unit (16#80# + Code mod 64), Encoded, Last);

      elsif Code <= 16#FFFF# then
         Append (uTUI.Code_Unit (16#E0# + Code / 4096), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#80# + Code / 64 mod 64), Encoded, Last);
         Append (uTUI.Code_Unit (16#80# + Code mod 64), Encoded, Last);

      else
         Append (uTUI.Code_Unit (16#F0# + Code / 262_144), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#80# + Code / 4096 mod 64), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#80# + Code / 64 mod 64), Encoded, Last);
         Append (uTUI.Code_Unit (16#80# + Code mod 64), Encoded, Last);
      end if;
   end Encode;

   ------------
   -- Encode --
   ------------

   procedure Encode
     (Item    : uTUI.Natural_32;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32)
   is
      use type A0B.Types.Unsigned_32;

      Aux : constant A0B.Types.Unsigned_32 := A0B.Types.Unsigned_32 (Item);

   begin
      if Aux > 9_999 then
         raise Program_Error with "Value too large for encoding";

      elsif Aux >= 1_000 then
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 1_000 mod 10)), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 100 mod 10)), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 10 mod 10)), Encoded, Last);
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);

      elsif Aux >= 100 then
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 100 mod 10)), Encoded, Last);
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 10 mod 10)), Encoded, Last);
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);

      elsif Aux >= 10 then
         Append
           (uTUI.Code_Unit (16#30# + (Aux / 10 mod 10)), Encoded, Last);
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);

      else
         Append (uTUI.Code_Unit (16#30# + (Aux mod 10)), Encoded, Last);
      end if;
   end Encode;

   --------------------------------------------
   -- Encode_CSI_Control_Sequence_Introducer --
   --------------------------------------------

   procedure Encode_CSI_Control_Sequence_Introducer
     (Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32) is
   begin
      Append (ESCAPE, Encoded, Last);
      Append (LEFT_SQUARE_BRACKET_0511, Encoded, Last);
   end Encode_CSI_Control_Sequence_Introducer;

   --------------------------------
   -- Encode_CUP_Cursor_Position --
   --------------------------------

   procedure Encode_CUP_Cursor_Position
     (Position : uTUI.Points.Point;
      Encoded  : in out uTUI.Code_Unit_Array;
      Last     : in out Natural_32) is
   begin
      Encode_CSI_Control_Sequence_Introducer (Encoded, Last);
      Encode (Natural_32 (Position.Row) + 1, Encoded, Last);
      Append (SEMICOLON_0311, Encoded, Last);
      Encode (Natural_32 (Position.Column) + 1, Encoded, Last);
      Append (LATIN_CAPITAL_LETTER_H_0408, Encoded, Last);
   end Encode_CUP_Cursor_Position;

   -------------------------------------
   -- Encode_DSR_Device_Status_Report --
   -------------------------------------

   procedure Encode_DSR_Device_Status_Report
     (Code    : uTUI.Natural_32;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out uTUI.Natural_32) is
   begin
      Encode_CSI_Control_Sequence_Introducer (Encoded, Last);
      Encode (Code, Encoded, Last);
      Append (LATIN_SMALL_LETTER_N_0614, Encoded, Last);
   end Encode_DSR_Device_Status_Report;

   ------------
   -- Encode --
   ------------

   procedure Encode
     (Cells   : uTUI.Cell_Buffers.Static_Cell_Buffer'Class;
      Encoded : out uTUI.Code_Unit_Array;
      Last    : out Natural_32)
   is
      Bounds : constant uTUI.Rectangles.Rectangle :=
        uTUI.Cell_Buffers.Durty_Bounds (Cells);
      Origin : constant uTUI.Points.Point :=
        uTUI.Cell_Buffers.Get_Origin (Cells);
      Style  : uTUI.Styles.Cell_Style :=
        uTUI.Cell_Buffers.Get (Cells, Origin).Style;
      Cell   : uTUI.Cell_Buffers.Cell;

   begin
      Last := Encoded'First - 1;

      uTUI.Styles.ANSI.Encode (Style, Encoded, Last);

      for Row in Bounds.Top .. Bounds.Bottom - 1 loop
         Encode_CUP_Cursor_Position ((Row, Bounds.Left), Encoded, Last);

         for Column in Bounds.Left .. Bounds.Right - 1 loop
            Cell := uTUI.Cell_Buffers.Get (Cells, (Row, Column));
            uTUI.Styles.ANSI.Encode (Style, Cell.Style, Encoded, Last);
            Style := Cell.Style;
            Encode (Cell.Code, Encoded, Last);
         end loop;
      end loop;
   end Encode;

end uTUI.Implementation.ANSI_Output_Encoders;
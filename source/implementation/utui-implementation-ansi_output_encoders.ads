--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

with uTUI.Cell_Buffers;
with uTUI.Points;

package uTUI.Implementation.ANSI_Output_Encoders
  with Pure
is

   procedure Encode
     (Cells   : uTUI.Cell_Buffers.Static_Cell_Buffer'Class;
      Encoded : out uTUI.Code_Unit_Array;
      Last    : out uTUI.Natural_32);

   procedure Encode_CUP_Cursor_Position
     (Position : uTUI.Points.Point;
      Encoded  : in out uTUI.Code_Unit_Array;
      Last     : in out uTUI.Natural_32);
   --  Encode CUP (Cursor Position)

   procedure Encode_DSR_Device_Status_Report
     (Code    : uTUI.Natural_32;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out uTUI.Natural_32);
   --  Encode DSR (Device Status Report)

private

   ESCAPE                      : constant uTUI.Code_Unit := 16#1B#;  --  ESC
   SEMICOLON_0311              : constant uTUI.Code_Unit := 16#3B#;  --  ';'
   LEFT_SQUARE_BRACKET_0511    : constant uTUI.Code_Unit := 16#5B#;  --  '['
   LATIN_CAPITAL_LETTER_H_0408 : constant uTUI.Code_Unit := 16#48#;  --  'H'
   --  LATIN_SMALL_LETTER_M : constant uTUI.Code_Unit := 16#6D#;  --  'm'
   LATIN_SMALL_LETTER_N_0614   : constant uTUI.Code_Unit := 16#6E#;  --  'n'

   procedure Append
     (Item    : uTUI.Code_Unit;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out uTUI.Natural_32);

   procedure Encode_CSI_Control_Sequence_Introducer
     (Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32);
   --  Encodes the CSI (Control Sequence Introducer) sequence.

end uTUI.Implementation.ANSI_Output_Encoders;
--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with A0B.Types.Enumerable;

package uTUI
  with Pure, No_Elaboration_Code_All
is

   type Row_Offset is new A0B.Types.Integer_32;
   subtype Row_Count is Row_Offset range 0 .. Row_Offset'Last;

   type Column_Offset is new A0B.Types.Integer_32;
   subtype Column_Count is Column_Offset range 0 .. Column_Offset'Last;

   type Code_Point is new A0B.Types.Unsigned_32 range 0 .. 16#10_FFFF#;

   type Code_Unit is new A0B.Types.Enumerable.Enumerable_8;

   type Code_Unit_Array is array (Positive range <>) of Code_Unit;

end uTUI;

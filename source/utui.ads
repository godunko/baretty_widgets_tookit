--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with A0B.Types.Enumerable;

package uTUI
  with Pure, No_Elaboration_Code_All
is

   type Code_Unit is new A0B.Types.Enumerable.Enumerable_8;

   type Code_Unit_Array is array (Positive range <>) of Code_Unit;

end uTUI;

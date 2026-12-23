--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package uTUI.Terminal
  with Pure, No_Elaboration_Code_All
is

   type Input_Token is record
      Code          : uTUI.Code_Unit       := uTUI.Code_Unit'Last;
      Reserved_12_8 : A0B.Types.Unsigned_5 := 0;
      Has_Code      : Boolean              := False;
      Error         : Boolean              := False;
      Timeout       : Boolean              := False;
   end record with Size => 16, Preelaborable_Initialization;

   for Input_Token use record
      Code          at 0 range 0 .. 7;
      Reserved_12_8 at 0 range 8 .. 12;
      Has_Code      at 0 range 13 .. 13;
      Error         at 0 range 14 .. 14;
      Timeout       at 0 range 15 .. 15;
   end record;

end uTUI.Terminal;
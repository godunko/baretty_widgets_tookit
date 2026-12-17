--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package uTUI.Terminal.Input is

   type Input_Token is record
      Code          : uTUI.Code_Unit;
      Reserved_12_8 : A0B.Types.Reserved_5 := A0B.Types.Zero;
      Has_Code      : Boolean;
      Error         : Boolean;
      Timeout       : Boolean;
   end record with Size => 16;

   for Input_Token use record
      Code          at 0 range 0 .. 7;
      Reserved_12_8 at 0 range 8 .. 12;
      Has_Code      at 0 range 13 .. 13;
      Error         at 0 range 14 .. 14;
      Timeout       at 0 range 15 .. 15;
   end record;

   procedure Initialize;

   procedure Finalize;

   function Get return Input_Token;

end uTUI.Terminal.Input;
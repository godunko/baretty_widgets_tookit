--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with A0B.Callbacks;

package uTUI.Terminal.Input is

   procedure Initialize (Input_Callback : A0B.Callbacks.Callback);

   procedure Finalize;

   function Get return Input_Token;

   procedure Output
     (Buffer      : aliased Code_Unit_Array;
      Last        : Natural_32;
      On_Finished : A0B.Callbacks.Callback);

end uTUI.Terminal.Input;
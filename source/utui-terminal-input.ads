--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package uTUI.Terminal.Input is

   procedure Initialize;

   procedure Finalize;

   function Get return Input_Token;

end uTUI.Terminal.Input;
--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Application;
with uTUI.Main_Windows;

package body Application is

   Main_Window : aliased uTUI.Main_Windows.Main_Window;

   --------------
   -- Finalize --
   --------------

   procedure Finalize is
   begin
      uTUI.Application.Finalize;
   end Finalize;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize is
   begin
      uTUI.Application.Initialize;
      uTUI.Application.Set_Root (Main_Window'Access);
   end Initialize;

   ---------
   -- Run --
   ---------

   procedure Run is
   begin
      uTUI.Application.Run;
   end Run;

end Application;
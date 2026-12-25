--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Application;
with uTUI.Main_Windows;
with uTUI.Widgets.Shells;

package body Application is

   Shell       : aliased uTUI.Widgets.Shells.Shell;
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
      Shell.Set_Root (Main_Window'Access);
      uTUI.Application.Set_Shell (Shell'Access);
   end Initialize;

   ---------
   -- Run --
   ---------

   procedure Run is
   begin
      uTUI.Application.Run;
   end Run;

end Application;
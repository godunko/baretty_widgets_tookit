--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package body uTUI.Implementation.Views_Aggregation is

   ------------
   -- Attach --
   ------------

   --  procedure Attach
   --    (Shell : not null uTUI.Types.Shell_Access;
   --     View  : not null View_Access) is
   --  begin
   --     View.Shell := Shell;
   --     Shell.Root := View;
   --  end Attach;

   ---------------
   -- Set_Shell --
   ---------------

   procedure Set_Shell
     (Self  : in out View_Aggregation'Class;
      Shell : uTUI.Types.Shell_Access) is
   begin
      Self.Shell := Shell;
   end Set_Shell;

end uTUI.Implementation.Views_Aggregation;
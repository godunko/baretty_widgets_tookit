--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

separate (uTUI.Widgets)
package body Views_Aggregation_Facet is

   ------------
   -- Attach --
   ------------

   --  procedure Attach
   --    (Shell : not null uTUI.Types.Shell_Access;
   --     View  : not null Widget_Access) is
   --  begin
   --     View.Shell := Shell;
   --     Shell.Root := View;
   --  end Attach;

   package body Internals is

      ---------------
      -- Get_Shell --
      ---------------

      function Get_Shell
        (Self : View_Aggregation'Class) return uTUI.Types.Shell_Access
      renames uTUI.Widgets.Views_Aggregation_Facet.Get_Shell;

      ---------------
      -- Set_Shell --
      ---------------

      procedure Set_Shell
        (Self  : in out View_Aggregation'Class;
         Shell : uTUI.Types.Shell_Access)
      renames uTUI.Widgets.Views_Aggregation_Facet.Set_Shell;

   end Internals;

   ---------------
   -- Set_Shell --
   ---------------

   procedure Set_Shell
     (Self  : in out View_Aggregation'Class;
      Shell : uTUI.Types.Shell_Access) is
   begin
      Self.Shell := Shell;
   end Set_Shell;

end Views_Aggregation_Facet;

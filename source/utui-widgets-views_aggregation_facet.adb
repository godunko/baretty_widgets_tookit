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

   ---------------
   -- Internals --
   ---------------

   package body Internals is

      ------------
      -- Attach --
      ------------

      procedure Attach
        (Container : not null uTUI.Types.Container_Access;
         Child     : not null Widget_Access)
      is
         Container_View : View_Aggregation renames
           View_Aggregation (Container.all);
         Child_View     : View_Aggregation renames
           View_Aggregation (Child.all);

      begin
         if Container_View.First = null then
            Child_View.Previous  := Child;
            Child_View.Next      := Child;
            Container_View.First := Child;

         else
            Child_View.Previous :=
              View_Aggregation (Container_View.First.all).Previous;
            Child_View.Next     := Container_View.First;
            View_Aggregation (Child_View.Previous.all).Next := Child;
            View_Aggregation (Child_View.Next.all).Previous := Child;
         end if;

         Child_View.Parent := Container;
      end Attach;

      -----------------
      -- First_Child --
      -----------------

      function First_Child (Self : View_Aggregation'Class) return Widget_Access
      is (Self.First);

      ---------------
      -- Get_Shell --
      ---------------

      function Get_Shell
        (Self : View_Aggregation'Class) return uTUI.Types.Shell_Access
      renames uTUI.Widgets.Views_Aggregation_Facet.Get_Shell;

      ------------------
      -- Next_Sibling --
      ------------------

      function Next_Sibling
        (Self : View_Aggregation'Class) return Widget_Access
      is (Self.Next);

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

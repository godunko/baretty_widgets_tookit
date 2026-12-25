--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

package body uTUI.Implementation.Views_Aggregation.Internals is

   ------------
   -- Attach --
   ------------

   --  procedure Attach
   --    (Self  : in out View_Aggregation'Class;
   --     Child : not null View_Access) is
   --  begin
   --     Child.Parent := Self'Unchecked_Access;

   --     if Self.First = null then
   --        --  List was empty

   --        Child.Next     := Child;
   --        Child.Previous := Child;

   --        Self.First     := Child;

   --     else
   --        Child.Next     := Self.First;
   --        Child.Previous := Self.First.Previous;

   --        Self.First.Previous.Next := Child;
   --        Self.First.Previous      := Child;
   --     end if;
   --  end Attach;

   ------------
   -- Detach --
   ------------

   --  procedure Detach
   --    (Self  : in out View_Aggregation'Class;
   --     Child : not null View_Access) is
   --  begin
   --     if Child.Next = Child then
   --        Self.First := null;

   --     else
   --        Child.Previous.Next := Child.Next;
   --        Child.Next.Previous := Child.Previous;

   --        if Self.First = Child then
   --           Self.First := Child.Next;
   --        end if;
   --     end if;

   --     Child.Parent   := null;
   --     Child.Previous := null;
   --     Child.Next     := null;
   --  end Detach;

   ----------------------------
   -- Would_Not_Create_Cycle --
   ----------------------------

   --  function Would_Not_Create_Cycle
   --    (Self  : in out View_Aggregation'Class;
   --     Child : not null View_Access) return Boolean
   --  is
   --     Current : uTUI.Types.Container_Access := Self'Unchecked_Access;

   --  begin
   --     while Current /= null loop
   --        if Current = Child then
   --           return False;
   --        end if;

   --        Current := Current.Parent;
   --     end loop;

   --     return True;
   --  end Would_Not_Create_Cycle;

end uTUI.Implementation.Views_Aggregation.Internals;

--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Internal subprograms for managing view aggregation, intended for use only
--  by containers.

package uTUI.Implementation.Views_Aggregation.Internals
  with Pure, Elaborate_Body
is

   --  procedure Attach
   --    (Self  : in out View_Aggregation'Class;
   --     Child : not null View_Access)
   --  with Pre =>
   --    Child.Internal_Aggregation_Parent = null
   --    and then Would_Not_Create_Cycle (Self, Child);
   --  Attach `Child` to `Self`, put it to the end of the children list. `Self`
   --  must designate a container, `Child` must be unattached, and the
   --  operation must not create a cycle.

   --  procedure Detach
   --    (Self  : in out View_Aggregation'Class;
   --     Child : not null View_Access);
   --  with Pre => Child.Internal_Aggregation_Parent = Self'Unchecked_Access;
   --  Detach `Child` from `Self`. `Child` must be attached to `Self`.

   --  function Would_Not_Create_Cycle
   --    (Self  : in out View_Aggregation'Class;
   --     Child : not null View_Access) return Boolean;

end uTUI.Implementation.Views_Aggregation.Internals;

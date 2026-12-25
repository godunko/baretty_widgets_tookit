--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Private type that stores view aggregation information and hides its
--  management from the public interface. Only containers are expected to
--  update it.

with uTUI.Implementation.Views_Geometry;
with uTUI.Types;

package uTUI.Implementation.Views_Aggregation
  with Pure
is

   type View_Aggregation is abstract limited
     new Views_Geometry.View_Geometry with private;

   type View_Access is access all View_Aggregation'Class
   with Storage_Size => 0;

   function Internal_Aggregation_Parent
     (Self : View_Aggregation'Class) return uTUI.Types.Container_Access;

private

   use type uTUI.Types.Container_Access;
   use type uTUI.Types.Shell_Access;

   type View_Aggregation is abstract limited
     new Views_Geometry.View_Geometry with
   record
      Shell    : uTUI.Types.Shell_Access     := null;
      Parent   : uTUI.Types.Container_Access := null;
      Previous : View_Access                 := null;
      Next     : View_Access                 := null;
      First    : View_Access                 := null;
   end record;
   --  Children form a circular doubly linked list.

   function Internal_Aggregation_Parent
     (Self : View_Aggregation'Class) return uTUI.Types.Container_Access
   is (Self.Parent);

   function Get_Shell
     (Self : View_Aggregation'Class) return uTUI.Types.Shell_Access
   is (Self.Shell);

   procedure Set_Shell
     (Self  : in out View_Aggregation'Class;
      Shell : uTUI.Types.Shell_Access)
   with Pre =>
     (Shell /= null and Self.Parent = null) or Shell = null;

   --  procedure Attach
   --    (Shell : not null uTUI.Types.Shell_Access;
   --     View  : not null View_Access);

end uTUI.Implementation.Views_Aggregation;

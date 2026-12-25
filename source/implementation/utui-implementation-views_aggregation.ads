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

   type View_Aggregation is abstract limited
     new Views_Geometry.View_Geometry with
   record
      Parent   : uTUI.Types.Container_Access := null;
      Previous : View_Access                 := null;
      Next     : View_Access                 := null;
      First    : View_Access                 := null;
   end record;
   --  Children form a circular doubly linked list.

   function Internal_Aggregation_Parent
     (Self : View_Aggregation'Class) return uTUI.Types.Container_Access
   is (Self.Parent);

end uTUI.Implementation.Views_Aggregation;

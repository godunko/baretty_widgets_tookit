--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Root type for all widgets

private with uTUI.Canvases;
private with uTUI.Events;
private with uTUI.Implementation.Views_Aggregation;
private with uTUI.Rectangles;
limited with uTUI.Widgets.Containers;

package uTUI.Widgets
  with Pure
is

   type Widget is abstract tagged limited private;

   type Widget_Access is access all Widget'Class with Storage_Size => 0;

   type Container_Access is access all uTUI.Widgets.Containers.Container'Class
   with Storage_Size => 0;

   function Parent (Self : Widget'Class) return Container_Access
   with Inline;
   --  Return the containing widget, or null when not attached.

   --  function Width (Self : Widget'Class) return uTUI.Column_Extent;

   --  function Height (Self : Widget'Class) return uTUI.Row_Extent;

private

   type Widget is abstract limited
     new uTUI.Implementation.Views_Aggregation.View_Aggregation
   with record
      Focus : Widget_Access;
   end record;

   not overriding procedure Query_Draw
     (Self   : in out Widget;
      Bounds : out uTUI.Rectangles.Rectangle);
   --  Request the bounds of the shell for drawing purposes. Empty rectangle
   --  means that redraw is not needed.

   not overriding procedure Draw
     (Self   : in out Widget;
      Canvas : in out uTUI.Canvases.Canvas'Class);

   overriding procedure On_Bounds_Changed (Self : in out Widget) is null;

   not overriding function On_Key_Preview
     (Self      : in out Widget;
      Key       : uTUI.Events.Key_Kind;
      Modifiers : uTUI.Events.Modifier_Set) return Boolean is (False);

   not overriding function On_Key_Target
     (Self      : in out Widget;
      Key       : uTUI.Events.Key_Kind;
      Modifiers : uTUI.Events.Modifier_Set) return Boolean is (False);

   not overriding function On_Key_Bubble
     (Self      : in out Widget;
      Key       : uTUI.Events.Key_Kind;
      Modifiers : uTUI.Events.Modifier_Set) return Boolean is (False);

   not overriding function On_Code_Point_Target
     (Self       : in out Widget;
      Code_Point : uTUI.Code_Point) return Boolean is (False);

   function Dispatch_Key
     (Self      : in out Widget'Class;
      Key       : uTUI.Events.Key_Kind;
      Modifiers : uTUI.Events.Modifier_Set) return Boolean;

   function Dispatch_Code_Point
     (Self       : in out Widget'Class;
      Code_Point : uTUI.Code_Point) return Boolean;

end uTUI.Widgets;
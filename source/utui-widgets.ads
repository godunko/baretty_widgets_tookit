--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Root type for all widgets

private with uTUI.Canvases;
private with uTUI.Events;
private with uTUI.Extents;
private with uTUI.Points;
private with uTUI.Rectangles;
with uTUI.Types;
private with uTUI.Vectors;

package uTUI.Widgets
  with Pure
is

   type Widget is abstract tagged limited private;

   type Widget_Access is access all Widget'Class with Storage_Size => 0;

   function Parent (Self : Widget'Class) return uTUI.Types.Container_Access
   with Inline;
   --  Return the containing widget, or null when not attached.

   --  function Width (Self : Widget'Class) return uTUI.Column_Extent;

   --  function Height (Self : Widget'Class) return uTUI.Row_Extent;

private

   ----------------------
   --  Geometry Facet  --
   ----------------------

   package Views_Geometry_Facet is

      type View_Geometry is abstract tagged limited private;

      function Width (Self : View_Geometry'Class) return uTUI.Column_Extent
      with Inline;
      --  Returns the width of the view.

      function Height (Self : View_Geometry'Class) return uTUI.Row_Extent
      with Inline;
      --  Returns the height of the view.

      function Extent (Self : View_Geometry'Class) return uTUI.Extents.Extent
      with Inline;
      --  Returns the extent of the view.

      not overriding procedure On_Bounds_Changed
        (View : in out View_Geometry) is abstract;
      --  Called when the bounds of the view have changed.

      package Internals is

         function Get_Bounds
           (View : View_Geometry'Class) return uTUI.Rectangles.Rectangle
         with Inline_Always;

         procedure Set_Bounds
           (View   : in out View_Geometry'Class;
            Bounds : uTUI.Rectangles.Rectangle)
         with Inline_Always;

         function Get_Displacement
           (View : View_Geometry'Class) return uTUI.Vectors.Vector
         with Inline_Always;

      end Internals;

   private

      type View_Geometry is abstract tagged limited record
         Bounds : uTUI.Rectangles.Rectangle;
      end record;

      function Origin (Self : View_Geometry'Class) return uTUI.Points.Point
      is ((Self.Bounds.Top, Self.Bounds.Left));

      procedure Set_Bounds
        (View   : in out View_Geometry'Class;
         Bounds : uTUI.Rectangles.Rectangle);

   end Views_Geometry_Facet;

   -----------------------------
   -- Views Aggregation Facet --
   -----------------------------

   package Views_Aggregation_Facet is

      type View_Aggregation is abstract limited
        new Views_Geometry_Facet.View_Geometry with private;

      function Internal_Aggregation_Parent
        (Self : View_Aggregation'Class) return uTUI.Types.Container_Access;

      package Internals is

         function First_Child
           (Self : View_Aggregation'Class) return Widget_Access
         with Inline_Always;

         function Next_Sibling
           (Self : View_Aggregation'Class) return Widget_Access
         with Inline_Always;

         function Get_Shell
           (Self : View_Aggregation'Class) return uTUI.Types.Shell_Access
         with Inline_Always;

         procedure Set_Shell
           (Self  : in out View_Aggregation'Class;
            Shell : uTUI.Types.Shell_Access)
         with Inline_Always;

         procedure Attach
           (Container : not null uTUI.Types.Container_Access;
            Child     : not null Widget_Access);

      end Internals;

   private

      use type uTUI.Types.Container_Access;
      use type uTUI.Types.Shell_Access;

      type View_Aggregation is abstract limited
        new Views_Geometry_Facet.View_Geometry with
      record
         Shell    : uTUI.Types.Shell_Access     := null;
         Parent   : uTUI.Types.Container_Access := null;
         Previous : Widget_Access               := null;
         Next     : Widget_Access               := null;
         First    : Widget_Access               := null;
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
      --     View  : not null Widget_Access);

   end Views_Aggregation_Facet;

   ---------------------------
   -- Views Rendering Facet --
   ---------------------------

   package Views_Rendering_Facet is

      type View_Renderable is abstract limited
        new Views_Aggregation_Facet.View_Aggregation
      with private;

      not overriding procedure Draw
        (Self   : in out View_Renderable;
         Canvas : in out uTUI.Canvases.Canvas'Class) is abstract;

      procedure Invalidate
        (Self : in out View_Renderable'Class;
         Area : uTUI.Rectangles.Rectangle);
      --  Invalidate the specified area of the view.

      procedure Draw_Children
        (Self   : in out View_Renderable'Class;
         Canvas : in out uTUI.Canvases.Canvas'Class);

   private

      type View_Renderable is abstract limited
        new Views_Aggregation_Facet.View_Aggregation
      with null record;

   end Views_Rendering_Facet;

   --------------
   --  Widget  --
   --------------

   type Widget is abstract limited
     new Views_Rendering_Facet.View_Renderable
   with record
      Focus : Widget_Access;
   end record;

   procedure Invalidate (Self : in out Widget'Class);
   --  Invalidate the whole area of the widget.

   overriding procedure Draw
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

   not overriding procedure On_Sensor
     (Self   : in out Widget;
      Sensor : uTUI.Events.Sensor_Identifier) is null;

   function Dispatch_Key
     (Self      : in out Widget'Class;
      Key       : uTUI.Events.Key_Kind;
      Modifiers : uTUI.Events.Modifier_Set) return Boolean;

   function Dispatch_Code_Point
     (Self       : in out Widget'Class;
      Code_Point : uTUI.Code_Point) return Boolean;

   procedure Dispatch_Sensor
     (Self   : in out Widget'Class;
      Sensor : uTUI.Events.Sensor_Identifier);

   function Parent (Self : Widget'Class) return uTUI.Types.Container_Access
   is (Self.Internal_Aggregation_Parent);

end uTUI.Widgets;

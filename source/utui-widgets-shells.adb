--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Extents;
with uTUI.Points;

package body uTUI.Widgets.Shells is

   --------------------
   -- Dispatch_Event --
   --------------------

   overriding procedure Dispatch_Event
     (Self  : in out Shell;
      Event : uTUI.Events.Event)
   is
      Done : Boolean with Unreferenced;

   begin
      case Event.Kind is
         when uTUI.Events.None =>
            null;

         when uTUI.Events.Char =>
            Done := Self.Root.On_Code_Point_Target (Event.Char);

         when uTUI.Events.Key =>
            Done := Self.Root.Dispatch_Key (Event.Key, Event.Modifiers);

         when uTUI.Events.Response =>
            Self.Viewport :=
               uTUI.Rectangles.Construct
                 (uTUI.Points.Point'(0, 0),
                  uTUI.Extents.Extent'
                    (Event.Response.Row, Event.Response.Column));
            Views_Geometry_Facet.Internals.Set_Bounds
              (Self.Root.all, Self.Viewport);
            Self.State := Redraw;

         when uTUI.Events.Sensor =>
            Self.Root.Dispatch_Sensor (Event.Sensor);
      end case;
   end Dispatch_Event;

   ----------
   -- Draw --
   ----------

   overriding procedure Draw
     (Self : in out Shell; Canvas : in out uTUI.Canvases.Canvas'Class) is
   begin
      if Self.State not in Redraw | Normal then
         return;
      end if;

      Self.State := Normal;

      if Self.Root /= null then
         Self.Root.Draw (Canvas);
      end if;
   end Draw;

   ----------------
   -- Invalidate --
   ----------------

   procedure Invalidate
     (Self : in out Shell'Class;
      Area : uTUI.Rectangles.Rectangle) is
   begin
      uTUI.Rectangles.Union
        (Self.Damaged,
         uTUI.Rectangles.Intersection (Area, Self.Viewport));
   end Invalidate;

   ------------------
   -- Need_Request --
   ------------------

   overriding procedure Need_Request
     (Self    : in out Shell;
      Request : in out uTUI.Shells.Request) is
   begin
      case Self.State is
         when Initial =>
            Request := (Kind => uTUI.Shells.CUP_DSR_6);
            Self.State := CUP_DSR_6;

         when CUP_DSR_6 =>
            Request := (Kind => uTUI.Shells.None);

         when Redraw | Normal =>
            Request := (Kind => uTUI.Shells.None);
      end case;
   end Need_Request;

   ----------------
   -- Query_Draw --
   ----------------

   overriding procedure Query_Draw
     (Self     : in out Shell;
      Viewport : out uTUI.Rectangles.Rectangle;
      Bounds   : out uTUI.Rectangles.Rectangle) is
   begin
      Viewport := Self.Viewport;

      if Self.State = Redraw then
         Bounds       := Self.Viewport;
         Self.Damaged := (others => <>);

      elsif Self.State = Normal then
         Bounds       := Self.Damaged;
         Self.Damaged := (others => <>);

      else
         Bounds := (others => <>);
      end if;
   end Query_Draw;

   --------------
   -- Set_Root --
   --------------

   procedure Set_Root
     (Self : in out Shell'Class; Root : uTUI.Widgets.Widget_Access) is
   begin
      Self.Root := Root;
      uTUI.Widgets.Views_Aggregation_Facet.Internals.Set_Shell
        (Root.all, Self'Unchecked_Access);
   end Set_Root;

end uTUI.Widgets.Shells;

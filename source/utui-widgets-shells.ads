--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Shell - top-level container for all other widgets.
--
--  Its primary role is to interface with the application's event loop. It
--  also responsible to handle screen resize events, detect and configure
--  use of terminal capabilities.

with uTUI.Canvases;
with uTUI.Events;
with uTUI.Rectangles;
with uTUI.Shells;

package uTUI.Widgets.Shells
  with Pure
is

   type Request_Kind is (None, CUP_DSR_6);

   type Request (Kind : Request_Kind := None) is record
      case Kind is
         when None =>
            null;

         when CUP_DSR_6 =>
            null;
      end case;
   end record;

   type Shell is  limited new uTUI.Shells.Abstract_Shell with private;

   procedure Set_Root
     (Self : in out Shell'Class; Root : uTUI.Widgets.Widget_Access);

   overriding procedure Query_Draw
     (Self     : in out Shell;
      Viewport : out uTUI.Rectangles.Rectangle;
      Bounds   : out uTUI.Rectangles.Rectangle);
   --  Request the bounds of the shell for drawing purposes. Empty rectangle
   --  means that redraw is not needed.

   procedure Invalidate
     (Self : in out Shell'Class;
      Area : uTUI.Rectangles.Rectangle);

   overriding procedure Draw
     (Self : in out Shell; Canvas : in out uTUI.Canvases.Canvas'Class);

   overriding procedure Dispatch_Event
     (Self  : in out Shell;
      Event : uTUI.Events.Event);

   overriding procedure Need_Request
     (Self    : in out Shell;
      Request : in out uTUI.Shells.Request);
   --  Called from the application's event loop to allow the shell to request
   --  information from the terminal.

private

   type State_Kind is (Initial, CUP_DSR_6, Redraw, Normal);

   type Shell is limited new uTUI.Shells.Abstract_Shell with record
      Root     : uTUI.Widgets.Widget_Access;
      State    : State_Kind := Initial;
      Damaged  : uTUI.Rectangles.Rectangle := (others => <>);
      Viewport : uTUI.Rectangles.Rectangle :=
        (Top => 0, Left => 0, Bottom => 24, Right => 79);
   end record;

end uTUI.Widgets.Shells;

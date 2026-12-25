--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Rectangles;
with uTUI.Canvases;
with uTUI.Events;

package uTUI.Shells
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

   type Abstract_Shell is limited interface;

   type Shell_Access is access all Abstract_Shell'Class with Storage_Size => 0;

   not overriding procedure Query_Draw
     (Self : in out Abstract_Shell; Bounds : out uTUI.Rectangles.Rectangle)
   is abstract;
   --  Request the bounds of the shell for drawing purposes. Empty rectangle
   --  means that redraw is not needed.

   not overriding procedure Draw
     (Self : in out Abstract_Shell; Canvas : in out uTUI.Canvases.Canvas'Class)
   is abstract;

   not overriding procedure Dispatch_Event
     (Self  : in out Abstract_Shell;
      Event : uTUI.Events.Event)
   is abstract;

   not overriding procedure Need_Request
     (Self    : in out Abstract_Shell;
      Request : in out uTUI.Shells.Request)
   is abstract;
   --  Called from the application's event loop to allow the shell to request
   --  information from the terminal.

end uTUI.Shells;
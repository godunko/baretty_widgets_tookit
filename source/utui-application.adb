--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with Ada.Unchecked_Conversion;

with A0B.Awaits;
with A0B.Callbacks.Generic_Parameterless;
with Atomic.Unsigned_32;

with uTUI.Canvases;
with uTUI.Events;
with uTUI.Cell_Buffers;
with uTUI.Implementation.ANSI_Input_Parsers;
with uTUI.Implementation.ANSI_Output_Encoders;
with uTUI.Implementation.Render_Planners;
with uTUI.Rectangles;
with uTUI.Shells;
with uTUI.Terminal.Input;
with uTUI.Terminal.Output;

package body uTUI.Application is

   Input_Parser : uTUI.Implementation.ANSI_Input_Parsers.ANSI_Input_Parser;
   Frame        : aliased uTUI.Cell_Buffers.Static_Cell_Buffer (256, 256, 256);
   Canvas       : uTUI.Canvases.Canvas (Frame'Access);
   Shell        : uTUI.Shells.Shell;
   Buffer       : uTUI.Code_Unit_Array (1 .. 4_096);
   Planner      : uTUI.Implementation.Render_Planners.Render_Planner
                    (Frame'Access);

   type Wakeup_Reason is (Terminal_Input);

   type Wakeup_Reason_Set is
     array (Wakeup_Reason) of Boolean with Component_Size => 1, Size => 32;

   function To_Reason_Set is
     new Ada.Unchecked_Conversion (Unsigned_32, Wakeup_Reason_Set);

   Await           : aliased A0B.Awaits.Await;
   Wakeup_Reasons  : aliased Atomic.Unsigned_32.Instance :=
     Atomic.Unsigned_32.Init (0);
   Done_Reasons    : Wakeup_Reason_Set := [others => False];
   Wakeup_Callback : constant A0B.Callbacks.Callback :=
     A0B.Awaits.Create_Callback (Await);

   procedure On_Terminal_Input;
   --  Callback for terminal input events. This callback is called from the
   --  context of another task or from the interrupt context.

   package On_Terminal_Input_Callbacks is
     new A0B.Callbacks.Generic_Parameterless (On_Terminal_Input);

   function Mask (Reason : Wakeup_Reason) return Unsigned_32;

   --------------
   -- Finalize --
   --------------

   procedure Finalize is
   begin
      uTUI.Terminal.Input.Finalize;
   end Finalize;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize is
   begin
      uTUI.Terminal.Input.Initialize (On_Terminal_Input_Callbacks.Create);
   end Initialize;

   ----------
   -- Mask --
   ----------

   function Mask (Reason : Wakeup_Reason) return Unsigned_32 is
      Value : aliased Unsigned_32 := 0;
      Bits  : Wakeup_Reason_Set with Import, Address => Value'Address;

   begin
      Bits (Reason) := True;

      return Value;
   end Mask;

   -----------------------
   -- On_Terminal_Input --
   -----------------------

   procedure On_Terminal_Input is
   begin
      Atomic.Unsigned_32.Op_OR (Wakeup_Reasons, Mask (Terminal_Input));
      A0B.Callbacks.Emit (Wakeup_Callback);
   end On_Terminal_Input;

   ---------
   -- Run --
   ---------

   procedure Run is
      use type uTUI.Events.Event_Kind;

      Request : uTUI.Shells.Request;
      Token   : uTUI.Terminal.Input_Token;
      Event   : uTUI.Events.Event;
      Last    : Natural_32;
      Success : Boolean := True;

   begin
      loop
         --  XXX It might be better to move request handling after completion
         --  of event dispatching.

         Shell.Need_Request (Request);

         case Request.Kind is
            when uTUI.Shells.None =>
               null;

            when uTUI.Shells.CUP_DSR_6 =>
               Last := Buffer'First - 1;
               uTUI.Implementation.ANSI_Output_Encoders
                 .Encode_CUP_Cursor_Position
                    ((9_998, 9_998), Buffer, Last => Last);
               uTUI.Implementation.ANSI_Output_Encoders
                 .Encode_DSR_Device_Status_Report
                    (6, Buffer, Last => Last);
               uTUI.Terminal.Output.Output (Buffer (Buffer'First .. Last));

               uTUI.Implementation.ANSI_Input_Parsers
                 .Enable_CPR_Active_Position_Report (Input_Parser);
         end case;

         if not Done_Reasons (Terminal_Input) then
            Token := uTUI.Terminal.Input.Get;

            if Token.Has_Code or Token.Error or Token.Timeout then
               uTUI.Implementation.ANSI_Input_Parsers.Process
                 (Input_Parser, Token);
               Event :=
                 uTUI.Implementation.ANSI_Input_Parsers.Get_Event
                   (Input_Parser);

               if Event.Kind /= uTUI.Events.None then
                  Shell.Dispatch_Event (Event);
               end if;

               if Event.Kind = uTUI.Events.Response then
                  --  Handle the response here

                  declare
                     Screen_Top  : constant uTUI.Row_Coordinate := 0;
                     Screen_Left : constant uTUI.Column_Coordinate := 0;

                  begin
                     uTUI.Implementation.Render_Planners.Initialize
                       (Planner,
                        (Top    => Screen_Top,
                         Right  => Screen_Left + Event.Response.Column,
                         Bottom => Screen_Top + Event.Response.Row,
                         Left   => Screen_Left));

                     declare
                        Area : uTUI.Rectangles.Rectangle;

                     begin
                        while uTUI.Implementation.Render_Planners.Next
                                (Planner, Area)
                        loop
                           Frame.Clear;
                           Shell.Draw (Canvas);
                           uTUI.Implementation.ANSI_Output_Encoders.Encode
                             (Canvas.Buffer.all, Buffer, Last => Last);
                           uTUI.Terminal.Output.Output
                             (Buffer (Buffer'First .. Last));
                        end loop;
                     end;
                  end;
               end if;

            else
               Done_Reasons (Terminal_Input) := True;
            end if;
         end if;

         if Done_Reasons (Terminal_Input) then
            A0B.Awaits.Suspend_Until_Callback (Await, Success);

            declare
               Reasons : Unsigned_32;

            begin
               Atomic.Unsigned_32.Exchange (Wakeup_Reasons, 0, Reasons);
               Done_Reasons := @ and not To_Reason_Set (Reasons);
            end;
         end if;
      end loop;
   end Run;

   --------------
   -- Set_Root --
   --------------

   procedure Set_Root (Root : not null uTUI.Widgets.Widget_Access) is
   begin
      Shell.Set_Root (Root);
   end Set_Root;

end uTUI.Application;

--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with Ada.Text_IO;

with uTUI.Canvases;
with uTUI.Events;
with uTUI.Cell_Buffers;
with uTUI.Implementation.ANSI_Input_Parsers;
with uTUI.Implementation.ANSI_Output_Encoders;
with uTUI.Implementation.Render_Planners;
with uTUI.Rectangles;
with uTUI.Terminal.Input;
with uTUI.Terminal.Output;
with uTUI.Widgets;

package body uTUI.Application is

   Input_Parser : uTUI.Implementation.ANSI_Input_Parsers.ANSI_Input_Parser;
   Frame        : aliased uTUI.Cell_Buffers.Static_Cell_Buffer (256, 256, 256);
   Canvas       : uTUI.Canvases.Canvas (Frame'Access);
   Root         : uTUI.Widgets.Widget;
   Buffer       : uTUI.Code_Unit_Array (1 .. 4_096);
   Planner      : uTUI.Implementation.Render_Planners.Render_Planner
                    (Frame'Access);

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
      uTUI.Terminal.Input.Initialize;
   end Initialize;

   ---------
   -- Run --
   ---------

   procedure Run is
      use type uTUI.Events.Event_Kind;

      Token : uTUI.Terminal.Input_Token;
      Event : uTUI.Events.Event;
      Last  : Natural_32;

   begin
      Frame.Set_Width (10);
      Frame.Set_Origin ((10, 10));
      Frame.Clear;

      --  Root.Draw (Canvas);
      --  uTUI.Implementation.ANSI_Output_Encoders.Encode
      --    (Canvas.Buffer.all, Buffer, Last => Last);
      --  uTUI.Terminal.Output.Output (Buffer (Buffer'First .. Last));

      Last := Buffer'First - 1;
      uTUI.Implementation.ANSI_Output_Encoders.Encode_CUP_Cursor_Position
        ((9_999, 9_999), Buffer, Last => Last);
      uTUI.Implementation.ANSI_Output_Encoders.Encode_DSR_Device_Status_Report
        (6, Buffer, Last => Last);
      uTUI.Terminal.Output.Output (Buffer (Buffer'First .. Last));

      uTUI.Implementation.ANSI_Input_Parsers.Enable_CPR_Active_Position_Report
        (Input_Parser);

      loop
         Token := uTUI.Terminal.Input.Get;

         if Token.Has_Code or Token.Error or Token.Timeout then
            uTUI.Implementation.ANSI_Input_Parsers.Process
              (Input_Parser, Token);
            Event :=
              uTUI.Implementation.ANSI_Input_Parsers.Get_Event (Input_Parser);

            if Event.Kind = uTUI.Events.Response then
               --  Handle the response here

               Ada.Text_IO.Put_Line
                 ("Response received:"
                  & Event.Response.Column'Image
                  & Event.Response.Row'Image);

               declare
                  Screen_Top  : constant uTUI.Row_Coordinate := 0;
                  Screen_Left : constant uTUI.Column_Coordinate := 0;

               begin
                  Root.Set_Bounds
                    ((Top    => Screen_Top,
                      Right  => Screen_Left + Event.Response.Column,
                      Bottom => Screen_Top + Event.Response.Row,
                      Left   => Screen_Left));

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
                        Root.Draw (Canvas);
                        uTUI.Implementation.ANSI_Output_Encoders.Encode
                          (Canvas.Buffer.all, Buffer, Last => Last);
                        uTUI.Terminal.Output.Output
                          (Buffer (Buffer'First .. Last));
                     end loop;
                  end;
               end;
            end if;

            if Event.Kind /= uTUI.Events.None then
               --  Handle the event here
               --  Ada.Text_IO.Put_Line ("Event received: " & Event'Image);
               Ada.Text_IO.Put_Line ("Event received:");
            end if;
         end if;
      end loop;
   end Run;

end uTUI.Application;

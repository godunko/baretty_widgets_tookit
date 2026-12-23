--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with Interfaces.C;
with System;

package body uTUI.Terminal.Input is

   task Input_Task;

   procedure terminal_initialize
     with Import, Convention => C, External_Name => "terminal_initialize";

   procedure terminal_finalize
     with Import, Convention => C, External_Name => "terminal_finalize";

   procedure terminal_shutdown
     with Import, Convention => C, External_Name => "terminal_shutdown";

   procedure terminal_io_poll
     (Code            : out uTUI.Code_Unit;
      Has_Code        : out Interfaces.C.C_bool;
      Timeout         : out Interfaces.C.C_bool;
      Shutdown        : out Interfaces.C.C_bool;
      Output_Finished : out Interfaces.C.C_bool)
     with Import, Convention => C, External_Name => "terminal_io_poll";

   procedure terminal_output
     (Buffer : System.Address; Length : Interfaces.C.size_t)
     with Import, Convention => C, External_Name => "terminal_output";

   Input_Callback  : A0B.Callbacks.Callback;
   Output_Callback : A0B.Callbacks.Callback;

   type Token_Index is mod 16;

   type Token_Array is array (Token_Index) of Input_Token;

   protected Queue is

      procedure Put (Item : Input_Token);

      procedure Get (Item : out Input_Token);

   private
      Buffer : Token_Array;
      Head   : Token_Index := Token_Index'First;
      Tail   : Token_Index := Token_Index'First;
   end Queue;

   --------------
   -- Finalize --
   --------------

   procedure Finalize is
   begin
      terminal_shutdown;
   end Finalize;

   ---------
   -- Get --
   ---------

   function Get return Input_Token is
   begin
      return Result : Input_Token do
         Queue.Get (Result);
      end return;
   end Get;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize (Input_Callback : A0B.Callbacks.Callback) is
   begin
      Input.Input_Callback := Input_Callback;
   end Initialize;

   ----------------
   -- Input_Task --
   ----------------

   task body Input_Task is
      use type Interfaces.C.C_bool;

      Shutdown        : Interfaces.C.C_bool := Interfaces.C.False;
      Has_Code        : Interfaces.C.C_bool;
      Timeout         : Interfaces.C.C_bool;
      Output_Finished : Interfaces.C.C_bool;
      Code            : uTUI.Code_Unit;

   begin
      terminal_initialize;

      loop
         terminal_io_poll
           (Code            => Code,
            Has_Code        => Has_Code,
            Timeout         => Timeout,
            Shutdown        => Shutdown,
            Output_Finished => Output_Finished);

         exit when Shutdown;

         if Output_Finished then
            A0B.Callbacks.Emit (Output_Callback);
         end if;

         if Has_Code then
            Queue.Put
              ((Code     => Code,
                Has_Code => True,
                Error    => False,
                Timeout  => Boolean (Timeout),
                others   => <>));

            A0B.Callbacks.Emit (Input_Callback);
         end if;
      end loop;

      terminal_finalize;
   end Input_Task;

   ------------
   -- Output --
   ------------

   procedure Output
     (Buffer      : aliased Code_Unit_Array;
      Last        : Natural_32;
      On_Finished : A0B.Callbacks.Callback) is
   begin
      Output_Callback := On_Finished;
      terminal_output
        (Buffer'Address, Interfaces.C.size_t (Last - Buffer'First + 1));
   end Output;

   -----------
   -- Queue --
   -----------

   protected body Queue is

      ---------
      -- Get --
      ---------

      procedure Get (Item : out Input_Token) is
      begin
         if Head = Tail then
            Item := (Code     => 0,
                     Has_Code => False,
                     Error    => False,
                     Timeout  => False,
                     others   => <>);

         else
            Head := @ + 1;
            Item := Buffer (Head);
            Buffer (Head) :=
              (Code     => 0,
               Has_Code => False,
               Error    => False,
               Timeout  => False,
               others   => <>);
         end if;
      end Get;

      ---------
      -- Put --
      ---------

      procedure Put (Item : Input_Token) is
      begin
         Tail := @ + 1;
         Buffer (Tail) := Item;
      end Put;

   end Queue;

end uTUI.Terminal.Input;

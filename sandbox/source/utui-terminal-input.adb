--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with Interfaces.C;

package body uTUI.Terminal.Input is

   task Input_Task;

   procedure terminal_initialize
     with Import, Convention => C, External_Name => "terminal_initialize";

   procedure terminal_finalize
     with Import, Convention => C, External_Name => "terminal_finalize";

   procedure terminal_shutdown
     with Import, Convention => C, External_Name => "terminal_shutdown";

   procedure terminal_input_poll
     (Code     : out uTUI.Code_Unit;
      Timeout  : out Interfaces.C.C_bool;
      Shutdown : in out Interfaces.C.C_bool)
     with Import, Convention => C, External_Name => "terminal_input_poll";

   protected Queue is

      procedure Put (Item : Input_Token);

      procedure Get (Item : out Input_Token);

   private
      Buffer : Input_Token;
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

   procedure Initialize is
   begin
      null;
   end Initialize;

   ----------------
   -- Input_Task --
   ----------------

   task body Input_Task is
      use type Interfaces.C.C_bool;

      Shutdown : Interfaces.C.C_bool := Interfaces.C.False;
      Timeout  : Interfaces.C.C_bool;
      Code     : uTUI.Code_Unit;

   begin
      terminal_initialize;

      loop
         terminal_input_poll
           (Code => Code, Timeout => Timeout, Shutdown => Shutdown);

         exit when Shutdown;

         Queue.Put
           ((Code     => Code,
             Has_Code => True,
             Error    => False,
             Timeout  => Boolean (Timeout),
             others   => <>));
      end loop;

      terminal_finalize;
   end Input_Task;

   -----------
   -- Queue --
   -----------

   protected body Queue is

      ---------
      -- Get --
      ---------

      procedure Get (Item : out Input_Token) is
      begin
         Item   := Buffer;
         Buffer :=
           (Code     => 0,
            Has_Code => False,
            Error    => False,
            Timeout  => False,
            others   => <>);
      end Get;

      ---------
      -- Put --
      ---------

      procedure Put (Item : Input_Token) is
      begin
         Buffer := Item;
      end Put;

   end Queue;

end uTUI.Terminal.Input;

with Ada.Text_IO;
with Ada.Integer_Text_IO;
with Ada.Float_Text_IO;
with Ada.Numerics.Elementary_Functions;
with Ada.Calendar;
with Ada.Calendar.Formatting;
with Ada.Command_Line;
with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Directories;
with Ada.Environment_Variables;
with Ada.Exceptions;
with Ada.Containers.Vectors;

use Ada.Text_IO;
use Ada.Integer_Text_IO;
use Ada.Float_Text_IO;
use Ada.Numerics.Elementary_Functions;
use Ada.Calendar;
use Ada.Calendar.Formatting;
use Ada.Command_Line;
use Ada.Strings.Unbounded;
use Ada.Strings.Unbounded.Text_IO;
use Ada.Exceptions;

procedure Filcop is
package String_Vectors is new Ada.Containers.Vectors(Index_Type => Natural, Element_Type => Unbounded_String);

use String_Vectors;

VERSION: constant String := "1.0.0";
DEFAULT_OUT_FILE: constant String := "./out/output.txt";
DEFAULT_LOG: constant String := "./out/log.txt";
DEFAULT_THREAD: constant Integer := 4;
DEFAULT_LIMIT_TIMES: constant Integer := 60;

I_FILES: Unbounded_String := Null_Unbounded_String;
O_FILES: Unbounded_String := To_Unbounded_String(DEFAULT_OUT_FILE);
LOG_RES: Unbounded_String := To_Unbounded_String(DEFAULT_LOG);
THREAD: Integer := DEFAULT_THREAD;
LIMIT_TIMES: Integer := DEFAULT_LIMIT_TIMES;
HELPS: Boolean := False;
ECHO_VERSE: Boolean := False;
HAS_ERROR: Boolean := False;

procedure ensure_log_directory is Log_Dir: constant String := Ada.Directories.Containing_Directory(To_String(LOG_RES));
begin
   if Log_Dir /= "" and then not Ada.Directories.Exists(Log_Dir) then
   Ada.Directories.Create_Path(Log_Dir);
end if;

exception
   when others => null;
   end ensure_log_directory;

procedure initialize_log_file is LOGS: File_Type;
begin
   ensure_log_directory;

   Create(LOGS, Out_File, To_String(LOG_RES));
   Put_Line(LOGS, "==========================================");
   Put_Line(LOGS, "FILCOP " & VERSION & " - Session Log");
   Put_Line(LOGS, "Start Time: " & Image(Clock));
   Put_Line(LOGS, "Developer: IbnuYasir");
   Put_Line(LOGS, "Email: abnyasir.kenka@gmail.com");
   Put_Line(LOGS, "==========================================");
   Put_Line(LOGS, "");
   Close(LOGS);
exception
   when others => null;
   end initialize_log_file;
procedure create_log_msg(Message: String; Log_Level: String := "INFO") is LOGS: File_Type; Timestamp: constant String := Image(Clock);
begin
begin
   Open(LOGS, Append_File, To_String(LOG_RES));
exception
   when Ada.Text_IO.Name_Error => initialize_log_file;
   Open(LOGS, Append_File, To_String(LOG_RES));
end;

Put_Line(LOGS, "[" & Timestamp & "] [" & Log_Level & "] " & Message);
Close(LOGS);

exception
   when others => null;
   end create_log_msg;

procedure report_error(Message: String) is
begin
   HAS_ERROR := True;
   Put_Line(Standard_Error, "Error: " & Message);
   create_log_msg("Error: " & Message, "ERROR");
end report_error;

procedure log_progress(Lines_Processed: Natural; Characters_Processed: Natural) is
begin
   if Lines_Processed mod 1000 = 0 then
   create_log_msg("Progress: " & Integer 'Image(Lines_Processed) & " lines, " & Integer' Image(Characters_Processed) & " characters", "INFO");
end if;
end log_progress;

procedure display_menus is
begin
   Put_Line("                                                               ");
   Put_Line("                                                               ");
   Put_Line("   ▄████████ ███  ███        ▄████████  ▄██████▄     ▄███████▄ ");
   Put_Line("  ███             ███       ███    ███ ███    ███   ███    ███ ");
   Put_Line("  ███        ███  ███       ███        ███    ███   ███    ███ ");
   Put_Line(" ▄███▄▄▄     ███  ███       ███        ███    ███   ███    ███ ");
   Put_Line(" ▀███▀▀▀     ███  ███       ███        ███    ███   ████████▀  ");
   Put_Line("  ███        ███  ███       ███        ███    ███   ███        ");
   Put_Line("  ███        ███  ███       ███    ███ ███    ███   ███        ");
   Put_Line("  ███        ███  █████████ ██████████  ▀██████▀   ████        ");
   Put_Line("                                                               ");
   Put_Line("                                                               ");
   Put_Line("Usage: Filcop [options]");
   New_Line;
   New_Line;
   Put_Line("Options:");
   Put_Line("  -i, --input <file>       Specify input file (required)");
   Put_Line("  -o, --output <file>      Specify output file (default: " & DEFAULT_OUT_FILE & ")");
   Put_Line("  -l, --log <file>         Specify log file (default: " & DEFAULT_LOG & ")");
   Put_Line("  -h, --help               Show this help message");
   Put_Line("  -v, --version            Show program version");
   New_Line;
   New_Line;
end display_menus;

procedure init_load_proccess is
   I_HANDLER: File_Type;
   O_HANDLER: File_Type;
   COUNT_LINE: Natural := 0;
   COUNT_CHARACTERS: Natural := 0;
   Start_Time: constant Time := Clock;
   End_Time: Time;
   Processing_Duration: Duration;
begin
   create_log_msg("Starting file processing", "INFO");

   if not Ada.Directories.Exists(To_String(I_FILES)) then
      report_error("Input file '" & To_String(I_FILES) & "' does not exist");
      return;
   end if;

   declare File_Size: constant Ada.Directories.File_Size := Ada.Directories.Size(To_String(I_FILES));

begin
   create_log_msg("Input file size: " & Ada.Directories.File_Size 'Image(File_Size) & " bytes", "INFO");
end;

declare Output_Dir: constant String := Ada.Directories.Containing_Directory(To_String(O_FILES));
begin
   if Output_Dir /= "" and then not Ada.Directories.Exists(Output_Dir) then 
      Ada.Directories.Create_Path(Output_Dir); create_log_msg("Created output directory: " & Output_Dir,"INFO");
   end if;

   exception
      when Ex: others => create_log_msg("Could not create output directory: " & Ada.Exceptions.Exception_Message(Ex), "WARN"); end; 
      begin
         Open(I_HANDLER, In_File, To_String(I_FILES)); Create(O_HANDLER, Out_File, To_String(O_FILES));
         
         create_log_msg("Files opened successfully", "INFO");
         create_log_msg("Input: " & To_String(I_FILES), "INFO");
         create_log_msg("Output: " & To_String(O_FILES), "INFO");
        
         Put_Line("Processing input file: " & To_String(I_FILES));
         
         while not End_Of_File(I_HANDLER)
            loop declare Line: constant String := Get_Line(I_HANDLER);
            begin
               COUNT_LINE := COUNT_LINE + 1; COUNT_CHARACTERS := COUNT_CHARACTERS + Line 'Length;
               Put_Line(O_HANDLER, Line);
               log_progress(COUNT_LINE, COUNT_CHARACTERS);
            
         if COUNT_LINE mod 100 = 0 then
            Put_Line("Processed" & Integer 'Image(COUNT_LINE) & " lines...");
         end if;
         end;
         end loop;
            
            Close(I_HANDLER); Close(O_HANDLER);
            End_Time := Clock; Processing_Duration := End_Time - Start_Time;
            
            Put_Line("Done!"); Put_Line("Lines processed: " & Integer 'Image(COUNT_LINE));
            Put_Line("Characters processed: " & Integer 'Image(COUNT_CHARACTERS));
            Put_Line("Output written to: " & To_String(O_FILES)); Put_Line("Processing time: " & Duration 'Image(Processing_Duration) & " seconds");            
            create_log_msg("Processing completed successfully", "INFO"); create_log_msg("Statistics: Lines=" & Integer 'Image(COUNT_LINE) & 
                            ", Characters=" & Integer 'Image(COUNT_CHARACTERS) &
                            ", Duration=" & Duration 'Image(Processing_Duration), "INFO");
                            
   exception
      when Ada.Text_IO.Name_Error => report_error("Could not open files for processing");
      when Ex: others => report_error("An error occurred during file processing: " & Ada.Exceptions.Exception_Message(Ex)); 
      
      if Is_Open(I_HANDLER) then
         Close(I_HANDLER);
      end if;
      if Is_Open(O_HANDLER) then
         Close(O_HANDLER);
      end if; end;
      end init_load_proccess;
                            
      procedure Parse_Command_Line is
         Arg_Count: constant Integer := Argument_Count; I: Integer := 1;
         begin
            create_log_msg("Parsing command line arguments", "INFO");
            
            while I <= Arg_Count
               loop declare Arg: constant String := Argument(I);
               begin
                  if Arg = "-i" or else Arg = "--input" then
                  if I < Arg_Count then
                     I := I + 1; I_FILES := To_Unbounded_String(Argument(I));
                     create_log_msg("Input file set to: " & To_String(I_FILES), "INFO");
                  else
                     report_error("Missing argument for " & Arg); HELPS := True;
                     return;
                  end if;
                  elsif Arg = "-o" or else Arg = "--output" then
                  if I < Arg_Count then
                     I := I + 1; O_FILES := To_Unbounded_String(Argument(I));
                     create_log_msg("Output file set to: " & To_String(O_FILES), "INFO");
                  else
                     report_error("Missing argument for " & Arg);
                     HELPS := True;
                     return;
                  end if;
                  elsif Arg = "-l" or else Arg = "--log" then
                  if I < Arg_Count then 
                     I := I + 1; LOG_RES := To_Unbounded_String(Argument(I));
                     create_log_msg("Log file set to: " & To_String(LOG_RES), "INFO");
                  else
                     report_error("Missing argument for " & Arg); HELPS := True;
                     return;
                  end if;


                  -- ========== DEVELOPMENT MODE: IS STILL NOT WORKING PROPERLY ==========
                  elsif Arg = "-t" or else Arg = "--THREAD" then
                  if I < Arg_Count then
                     I := I + 1;
                     declare THREAD_Str: constant String := Argument(I);
                     begin
                        THREAD := Integer 'Value(THREAD_Str);
                        if THREAD <= 0 then
                           report_error("Number of THREAD must be positive");
                           HELPS := True;
                           return;
                        end if;
                        exception when Constraint_Error => report_error("Invalid number for THREAD: " & THREAD_Str);
                           HELPS := True;
                           return;
                        end;
                        else
                           report_error("Missing argument for " & Arg); HELPS := True;
                           return;
                        end if;
                        elsif Arg = "-T" or else Arg = "--LIMIT_TIMES" then
                        if I < Arg_Count then
                           I := I + 1;
                           declare LIMIT_TIMES_Str: constant String := Argument(I);
                           begin
                              LIMIT_TIMES := Integer 'Value(LIMIT_TIMES_Str);
                        if LIMIT_TIMES < 0 then report_error("LIMIT_TIMES must be non-negative"); HELPS := True;
                           return;
                        end if;
                        exception when Constraint_Error => report_error("Invalid number for LIMIT_TIMES: " & LIMIT_TIMES_Str); HELPS := True;
                            return;
                        end;
                            -- ========== DEVELOPMENT MODE: IS STILL NOT WORKING PROPERLY ==========


                        else
                           report_error("Missing argument for " & Arg); HELPS := True;
                           return;
                        end if;
                        elsif Arg = "-h" or else Arg = "--help" then
                           HELPS := True;
                           return;
                        elsif Arg = "-v" or else Arg = "--version" then
                           ECHO_VERSE := True;
                           return;
                        else
                           report_error("Unknown option " & Arg); HELPS := True;
                           return;
                        end if;
                        end;
                           I := I + 1;
                        end loop;
                            

create_log_msg("Command line parsing completed", "INFO"); end Parse_Command_Line;
begin
   initialize_log_file; create_log_msg("Program started", "INFO");
   Parse_Command_Line;
if HELPS and not HAS_ERROR then
   create_log_msg("Help requested, showing menu", "INFO");
   display_menus;
   return;
elsif HELPS and HAS_ERROR then
   return;
end if;
if ECHO_VERSE then 
   create_log_msg("Version requested", "INFO"); Put_Line("Filcop version " & VERSION);
   return;
end if;
if I_FILES = Null_Unbounded_String then
   create_log_msg("No input file specified, showing help", "INFO");
   Put_Line("Error: Input file is required. Use -i or --input to specify input file."); Put_Line("Use --help for more information.");
   return;
end if;
   init_load_proccess;
if not HAS_ERROR then
   create_log_msg("Program finished successfully", "INFO");
end if;
exception
   when E: others => report_error("Fatal error: " & Exception_Message(E));
end Filcop;                            
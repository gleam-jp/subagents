import argv
import filepath
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile
import snag.{type Snag}

/// Custom error types for better error messages
pub type AppError {
  NoArgumentsProvided
  SourceFileNotFound(filename: String)
  DirectoryCreationFailed(path: String, reason: String)
  FileCopyFailed(source: String, destination: String, reason: String)
}

/// Convert AppError to Snag for error handling
fn app_error_to_snag(error: AppError) -> Snag {
  case error {
    NoArgumentsProvided ->
      snag.new(
        "No agent names provided.\n\nUsage: gleam run -- <agent1> [agent2] ...\n\nExample:\n  gleam run -- gleam-pro\n  gleam run -- gleam-pro typescript-pro",
      )
    SourceFileNotFound(filename) ->
      snag.new("Source file not found: " <> filename)
    DirectoryCreationFailed(path, reason) ->
      snag.new("Failed to create directory '" <> path <> "': " <> reason)
    FileCopyFailed(source, destination, reason) ->
      snag.new(
        "Failed to copy '"
        <> source
        <> "' to '"
        <> destination
        <> "': "
        <> reason,
      )
  }
}

/// Get the base directory of the project
fn get_base_dir() -> String {
  // Get current working directory or use "." as fallback
  simplifile.current_directory()
  |> result.unwrap(".")
}

/// Ensure the .claude/agents directory exists
fn ensure_agents_directory(base_dir: String) -> snag.Result(Nil) {
  let agents_dir = filepath.join(base_dir, ".claude/agents")

  case simplifile.is_directory(agents_dir) {
    Ok(True) -> Ok(Nil)
    Ok(False) | Error(_) ->
      simplifile.create_directory_all(agents_dir)
      |> result.map_error(fn(error) {
        DirectoryCreationFailed(agents_dir, string.inspect(error))
        |> app_error_to_snag
      })
  }
}

/// Build file paths for source and destination
fn build_file_paths(base_dir: String, agent_name: String) -> #(String, String) {
  let filename = agent_name <> ".md"
  let source = filepath.join(base_dir, "src/agents/" <> filename)
  let destination = filepath.join(base_dir, ".claude/agents/" <> filename)
  #(source, destination)
}

/// Copy a single agent file from src/agents to .claude/agents
fn copy_agent_file(base_dir: String, agent_name: String) -> snag.Result(Nil) {
  let #(source, destination) = build_file_paths(base_dir, agent_name)

  // Check if source file exists
  case simplifile.is_file(source) {
    Ok(True) -> {
      // Copy the file
      simplifile.copy_file(source, destination)
      |> result.map_error(fn(error) {
        FileCopyFailed(source, destination, string.inspect(error))
        |> app_error_to_snag
      })
      |> result.map(fn(_) {
        io.println("Copied: " <> agent_name <> ".md")
        Nil
      })
    }
    Ok(False) | Error(_) ->
      SourceFileNotFound(source)
      |> app_error_to_snag
      |> Error
  }
}

/// Process all agent names provided as arguments
fn process_agents(agent_names: List(String)) -> snag.Result(Nil) {
  case agent_names {
    [] -> Error(app_error_to_snag(NoArgumentsProvided))
    names -> {
      let base_dir = get_base_dir()

      // Ensure .claude/agents directory exists
      use _ <- result.try(ensure_agents_directory(base_dir))

      // Copy each agent file
      names
      |> list.try_each(fn(agent_name) { copy_agent_file(base_dir, agent_name) })
      |> result.map(fn(_) {
        io.println(
          "\nSuccessfully copied "
          <> string.inspect(list.length(names))
          <> " agent file(s).",
        )
        Nil
      })
    }
  }
}

pub fn main() -> Nil {
  // Get command line arguments (excluding the program name)
  let args = argv.load().arguments

  // Process the agent names
  case process_agents(args) {
    Ok(_) -> Nil
    Error(error) -> {
      io.println_error("Error: " <> snag.pretty_print(error))
      // Exit with error code
      halt(1)
    }
  }
}

/// Exit the program with a specific error code
@external(erlang, "erlang", "halt")
@external(javascript, "../subagents_ffi.mjs", "halt")
fn halt(code: Int) -> Nil

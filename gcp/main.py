import os
import importlib

module = importlib.import_module(f"functions.{os.environ['FUNCTION_NAME']}")
handler = module.handler

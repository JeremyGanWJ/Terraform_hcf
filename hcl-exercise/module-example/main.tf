# A minimal module: it takes no inputs and returns one output.
# The root reads it as module.my_module.greeting.
output "greeting" {
  value = "Hello from module-example"
}

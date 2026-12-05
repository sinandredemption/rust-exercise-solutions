//! Hello World module
kernel::macros::module! {
    type: HelloWorld,
    name: "rfl_lab",
    license: "GPL",
}
struct HelloWorld {
}

impl kernel::Module for HelloWorld {
    fn init(_module: &'static kernel::ThisModule) -> kernel::error::Result<Self> {
        kernel::pr_info!("Howdy from kernel Land!\n");
        Ok(HelloWorld {})
    }
}

impl Drop for HelloWorld {
    fn drop(&mut self) {
        kernel::pr_info!("Goodbye to kernel land!\n");
    }
}

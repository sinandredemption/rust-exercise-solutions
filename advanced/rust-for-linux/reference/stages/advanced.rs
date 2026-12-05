// SPDX-License-Identifier: GPL-2.0
//! Rust-for-Linux lab.
use core::pin::Pin;
use kernel::{
    fs::{File, Kiocb},
    iov::{IovIterDest, IovIterSource},
    new_mutex,
    sync::Mutex,
    miscdevice::{MiscDevice, MiscDeviceOptions, MiscDeviceRegistration},
    prelude::*,
    types::ForeignOwnable,
};
module! {
    type: Lab,
    name: "rfl_lab",
    description: "Rust misc device lab",
    license: "GPL",
}

#[pin_data(PinnedDrop)]
struct Lab {
    #[pin]
    _reg: MiscDeviceRegistration<Session>,
}
impl kernel::InPlaceModule for Lab {
    fn init(_: &'static ThisModule) -> impl PinInit<Self, Error> {
        let opts = MiscDeviceOptions { name: c"rfl-lab" };
        pr_info!("rfl_lab: register\n");
        try_pin_init!(Self { _reg <- MiscDeviceRegistration::register(opts) })
    }
}
#[pinned_drop]
impl PinnedDrop for Lab {
    fn drop(self: Pin<&mut Self>) { pr_info!("rfl_lab: dropping registration\n"); }
}

const HELLO: u32 = kernel::ioctl::_IO(b'|' as u32, 0x80);

const CAP: usize = 256;
struct Buffer { bytes: [u8; CAP], len: usize, cursor: i64 }
#[pin_data]
struct Session {
    #[pin]
    data: Mutex<Buffer>,
}
#[vtable]
impl MiscDevice for Session {
    type Ptr = Pin<KBox<Self>>;
    fn open(_: &File, _: &MiscDeviceRegistration<Self>) -> Result<Self::Ptr> {
        let session = KBox::try_pin_init(try_pin_init!(Self {
            data <- new_mutex!(Buffer { bytes: [0; CAP], len: 0, cursor: 0 }),
        }), GFP_KERNEL)?;
        pr_info!("rfl_lab: open\n");
        Ok(session)
    }

    fn ioctl(_: <Self::Ptr as ForeignOwnable>::Borrowed<'_>, _: &File, cmd: u32, _: usize) -> Result<isize> {
        match cmd {
            HELLO => { pr_info!("rfl_lab: hello\n"); Ok(0) }
            _ => Err(ENOTTY),
        }
    }

    fn read_iter(io: Kiocb<'_, Self::Ptr>, dst: &mut IovIterDest<'_>) -> Result<usize> {
        if dst.is_empty() {
            return Ok(0);
        }
        let session = io.file();
        let mut data = session.data.lock();
        let mut cursor = data.cursor;
        if cursor as usize >= data.len {
            return Ok(0);
        }
        let n = dst.simple_read_from_buffer(&mut cursor, &data.bytes[..data.len])?;
        if n == 0 {
            return Err(EFAULT);
        }
        data.cursor = cursor;
        Ok(n)
    }

    fn write_iter(io: Kiocb<'_, Self::Ptr>, src: &mut IovIterSource<'_>) -> Result<usize> {
        if src.is_empty() {
            return Ok(0);
        }
        let session = io.file();
        let mut data = session.data.lock();
        let mut scratch = [0u8; CAP];
        let n = src.copy_from_iter(&mut scratch);
        if n == 0 {
            return Err(EFAULT);
        }
        data.bytes[..n].copy_from_slice(&scratch[..n]);
        data.len = n;
        data.cursor = 0;
        Ok(n)
    }
}

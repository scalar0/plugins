use core::ffi::c_char;
use core::marker::{PhantomData, PhantomPinned};
use core::ptr::NonNull;
use std::ffi::{CString, NulError};

#[repr(C)]
struct NoticeHandle {
    _private: [u8; 0],
    _marker: PhantomData<(*mut u8, PhantomPinned)>,
}

unsafe extern "C" {
    fn notice_register(label: *const c_char) -> *mut NoticeHandle;
    fn notice_write(handle: *const NoticeHandle);
    fn notice_unregister(handle: *mut NoticeHandle);
    fn notice_write_once(label: *const c_char);
}

#[derive(Debug)]
pub enum NoticeError {
    InteriorNul(NulError),
    RegistrationFailed,
}

pub struct Notice {
    handle: NonNull<NoticeHandle>,
}

impl Notice {
    pub fn register(label: &str) -> Result<Self, NoticeError> {
        let label = CString::new(label).map_err(NoticeError::InteriorNul)?;
        // SAFETY: The label stays readable for the call.
        let handle = unsafe { notice_register(label.as_ptr()) };
        let handle = NonNull::new(handle).ok_or(NoticeError::RegistrationFailed)?;
        Ok(Self { handle })
    }

    pub fn write(&self) {
        // SAFETY: The notice owns a live registration.
        unsafe { notice_write(self.handle.as_ptr()) };
    }
}

impl Drop for Notice {
    fn drop(&mut self) {
        // SAFETY: The notice releases its live registration once.
        unsafe { notice_unregister(self.handle.as_ptr()) };
    }
}

pub fn write_once(label: &str) -> Result<(), NulError> {
    let label = CString::new(label)?;
    // SAFETY: The call reads the label only before it returns.
    unsafe { notice_write_once(label.as_ptr()) };
    Ok(())
}

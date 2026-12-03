const cloudinary = require("cloudinary").v2;
const ApiError = require("./ApiError");

let configured = false;
function ensureConfigured() {
  if (configured) return;
  const { CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET } =
    process.env;
  if (!CLOUDINARY_CLOUD_NAME || !CLOUDINARY_API_KEY || !CLOUDINARY_API_SECRET) {
    throw new ApiError(503, "Cloudinary belum dikonfigurasi di file .env");
  }
  cloudinary.config({
    cloud_name: CLOUDINARY_CLOUD_NAME,
    api_key: CLOUDINARY_API_KEY,
    api_secret: CLOUDINARY_API_SECRET,
    secure: true,
  });
  configured = true;
}

// Upload buffer (dari multer memoryStorage) -> { url, publicId }
function uploadBuffer(buffer, folder) {
  ensureConfigured();
  return new Promise((resolve, reject) => {
    const stream = cloudinary.uploader.upload_stream(
      { folder, resource_type: "image" },
      (err, result) => {
        if (err) return reject(new ApiError(502, "Upload gambar gagal: " + err.message));
        resolve({ url: result.secure_url, publicId: result.public_id });
      }
    );
    stream.end(buffer);
  });
}

// Hapus gambar lama. Kegagalan hapus tidak boleh menggagalkan request utama.
async function destroyImage(publicId) {
  if (!publicId) return;
  try {
    ensureConfigured();
    await cloudinary.uploader.destroy(publicId);
  } catch (err) {
    console.warn("Gagal menghapus gambar Cloudinary:", publicId, err.message);
  }
}

module.exports = { uploadBuffer, destroyImage };

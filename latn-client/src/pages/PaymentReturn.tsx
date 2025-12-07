import { useEffect, useState } from "react";
import { useNavigate, useLocation } from "react-router-dom";
import { Box, CircularProgress, Typography } from "@mui/material";
import CheckCircleOutline from "@mui/icons-material/CheckCircleOutline";
import ErrorOutline from "@mui/icons-material/ErrorOutline";
import api from "../api/axios";
import { useCart } from "../contexts/CartContext";

export default function PaymentReturn() {
  const navigate = useNavigate();
  const { search } = useLocation();
  const { refresh } = useCart();

  const [status, setStatus] = useState<"loading" | "success" | "failed">(
    "loading"
  );

  useEffect(() => {
    const params = new URLSearchParams(search);

    const code = params.get("vnp_ResponseCode");
    const orderId = params.get("vnp_TxnRef");

    if (!orderId) {
      setStatus("failed");
      return;
    }

    // ================================
    //  🔥 SUCCESSFUL PAYMENT
    // ================================
    if (code === "00") {
      setStatus("success");

      // ⏳ Wait for backend IPN to finish
      setTimeout(async () => {
        try {
          // 🔥 Read selected cart items from localStorage
          const raw = localStorage.getItem("cart_items_to_remove");
          const itemsToRemove: string[] = raw ? JSON.parse(raw) : [];

          if (itemsToRemove.length > 0) {
            console.log("🧺 Đang xóa cart items:", itemsToRemove);

            for (const id of itemsToRemove) {
              try {
                await api.delete(`/cart/items/${id}`);
              } catch (e) {
                console.warn("Không xoá được item:", id, e);
              }
            }
          }

          // 🧹 Xoá localStorage ngay sau khi dùng xong
          localStorage.removeItem("cart_items_to_remove");

          // Refresh cart FE
          await refresh();
        } catch (err) {
          console.log("⚠️ Lỗi xoá giỏ hàng sau thanh toán:", err);
        }

        // Redirect to order detail
        navigate(`/orders/${orderId}`, { replace: true });
      }, 1200);
    } else {
      // ❌ FAILED PAYMENT
      setStatus("failed");
    }
  }, [search, navigate, refresh]);

  return (
    <Box
      sx={{
        minHeight: "70vh",
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
      }}
    >
      {status === "loading" && (
        <>
          <CircularProgress />
          <Typography mt={2}>Đang xử lý thanh toán...</Typography>
        </>
      )}

      {status === "success" && (
        <>
          <CheckCircleOutline color="success" sx={{ fontSize: 80 }} />
          <Typography variant="h5" fontWeight={600} mt={2}>
            Thanh toán thành công 🎉
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Hệ thống đang chuyển bạn về trang chi tiết đơn hàng...
          </Typography>
        </>
      )}

      {status === "failed" && (
        <>
          <ErrorOutline color="error" sx={{ fontSize: 80 }} />
          <Typography variant="h5" fontWeight={600} mt={2}>
            Thanh toán thất bại ❌
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Vui lòng thử lại hoặc liên hệ hỗ trợ.
          </Typography>
        </>
      )}
    </Box>
  );
}

import { useState, useEffect } from "react";
import { Box, Button, Snackbar, Alert, Typography } from "@mui/material";
import api from "../api/axios";
import { useAuth } from "../contexts/AuthContext";

// 📌 Danh sách ô quà 3x3 (ô giữa là nút quay)
const boxes = [
  { id: 0, icon: "🎟️", label: "Voucher đặc biệt", type: "voucher" },
  { id: 1, icon: "🎁", label: "Quà bí ẩn", type: "gift" },
  { id: 2, icon: "😢", label: "Chúc may mắn\nlần sau", type: "lose" },
  { id: 3, icon: "🎁", label: "Quà bất ngờ", type: "gift" },

  { id: 4, center: true }, // Ô giữa là nút QUAY

  { id: 5, icon: "🎟️", label: "Voucher cao cấp", type: "voucher" },
  { id: 6, icon: "🎁", label: "Quà VIP", type: "gift" },
  { id: 7, icon: "🎟️", label: "Voucher bất kỳ", type: "voucher" },
  { id: 8, icon: "😢", label: "Không trúng", type: "lose" },
];

export default function LuckyWheelPage() {
  const { user } = useAuth();
  const [activeIndex, setActiveIndex] = useState(-1);
  const [spinning, setSpinning] = useState(false);
  const [snack, setSnack] = useState({ open: false, message: "", severity: "info" });

  // 📌 Hàm chạy random highlight
  const startSpin = () => {
    if (!user)
      return setSnack({
        open: true,
        message: "⚠️ Bạn phải đăng nhập để quay thưởng!",
        severity: "warning",
      });

    if (spinning) return;

    setSpinning(true);

    let index = 0;
    let speed = 80; // tốc độ highlight
    const totalCycles = 25 + Math.floor(Math.random() * 10); // số vòng
    let cycles = 0;

    const timer = setInterval(() => {
      setActiveIndex(index);
      index = (index + 1) % boxes.length;

      cycles++;
     if (cycles > totalCycles) {
  clearInterval(timer);
  setSpinning(false);

  // Tính ô dừng
  let resultIndex = (index - 1 + boxes.length) % boxes.length;

  // Danh sách ô hợp lệ (0–8 trừ ô số 4 là nút QUAY)
  const validIndexes = boxes.map((b) => b.id).filter((id) => id !== 4);

  // Nếu dừng vào ô 4 (nút QUAY) → random lại sang ô khác gần nhất
  if (resultIndex === 4) {
    resultIndex = validIndexes[Math.floor(Math.random() * validIndexes.length)];
    setActiveIndex(resultIndex); // highlight đúng ô mới
  }

  const prize = boxes[resultIndex];
  handlePrize(prize);
}


      // chạy càng lúc càng chậm
      if (cycles > totalCycles - 10) speed += 35;
    }, speed);
  };

  // 📌 Nhận thưởng giống bản cũ
  const handlePrize = async (prize: any) => {
    if (!prize || prize.center) return;

    try {
      if (prize.type === "lose") {
        return setSnack({
          open: true,
          message: "😢 Chúc bạn may mắn lần sau!",
          severity: "info",
        });
      }

      if (prize.type === "voucher") {
        const res = await api.get("/coupon/random");
        return setSnack({
          open: true,
          message: `🎟️ Voucher: ${res.data.coupon?.code || res.data.code}`,
          severity: "success",
        });
      }

      if (prize.type === "gift") {
        const prodRes = await api.get("/product");
        const randomProduct = prodRes.data[Math.floor(Math.random() * prodRes.data.length)];
        await api.post(`/cart/free/${randomProduct.id}`);

        return setSnack({
          open: true,
          message: `🎁 Bạn nhận miễn phí: ${randomProduct.name}`,
          severity: "success",
        });
      }
    } catch {
      setSnack({ open: true, message: "❌ Lỗi xử lý phần thưởng!", severity: "error" });
    }
  };

  return (
    <Box
      sx={{
        minHeight: "100vh",
        bgcolor: "#000914",
        color: "white",
        pt: 5,
        textAlign: "center",
      }}
    >
      <Typography variant="h4" fontWeight={900} sx={{ mb: 3, color: "#00e5ff" }}>
        🎯 VÒNG QUAY MAY MẮN LATN
      </Typography>

      {/* GRID 3x3 */}
      <Box
        sx={{
          width: 360,
          height: 360,
          mx: "auto",
          display: "grid",
          gridTemplateColumns: "repeat(3, 1fr)",
          gap: 1.5,
        }}
      >
        {boxes.map((b, i) => (
          <Box
            key={i}
            onClick={b.center ? startSpin : undefined}
            sx={{
              height: 110,
              borderRadius: 2,
              bgcolor: b.center ? "#ff0034" : "#012b45",
              border: activeIndex === i && !b.center ? "4px solid #00e5ff" : "2px solid #004d80",
              boxShadow:
                activeIndex === i
                  ? "0 0 15px #00e5ff"
                  : "0 0 6px rgba(0,150,255,0.3)",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              cursor: b.center ? "pointer" : "default",
              transition: "0.12s",
              textAlign: "center",
              px: 1,
              whiteSpace: "pre-line",
              fontSize: 17,
            }}
          >
            {b.center ? (
              <Typography fontWeight={800} fontSize={20}>QUAY</Typography>
            ) : (
              <Box>
                <div style={{ fontSize: 28 }}>{b.icon}</div>
                <div style={{ fontSize: 13 }}>{b.label}</div>
              </Box>
            )}
          </Box>
        ))}
      </Box>

      {/* THÔNG BÁO */}
      <Snackbar
        open={snack.open}
        autoHideDuration={3500}
        onClose={() => setSnack({ ...snack, open: false })}
        anchorOrigin={{ vertical: "bottom", horizontal: "center" }}
      >
        <Alert severity={snack.severity as any}>{snack.message}</Alert>
      </Snackbar>
    </Box>
  );
}

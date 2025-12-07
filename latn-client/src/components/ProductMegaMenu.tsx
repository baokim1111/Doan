import React, { useEffect, useState } from "react";
import {
  Box,
  Typography,
  CircularProgress,
  Divider,
  Grid,
  Accordion,
  AccordionSummary,
  AccordionDetails,
} from "@mui/material";
import ExpandMoreIcon from "@mui/icons-material/ExpandMore";
import { useNavigate } from "react-router-dom";
import api from "../api/axios";

export default function ProductMegaMenu({
  mobile = false,
  closeDrawer,
}: {
  mobile?: boolean;
  closeDrawer?: () => void;
}) {
  const [categories, setCategories] = useState<any[]>([]);
  const [brands, setBrands] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const nav = useNavigate();

  useEffect(() => {
    Promise.all([api.get("/category"), api.get("/brand")])
      .then(([catRes, brRes]) => {
        setCategories(catRes.data || []);
        setBrands(brRes.data || []);
      })
      .catch(console.error)
      .finally(() => setLoading(false));
  }, []);

  if (loading) {
    return (
      <Box sx={{ p: 4, textAlign: "center", width: 800, color: "#FFD700" }}>
        <CircularProgress size={24} sx={{ color: "#FFD700" }} />
      </Box>
    );
  }

  const chunkArray = (arr: any[], size: number) => {
    const chunks = [];
    for (let i = 0; i < arr.length; i += size) chunks.push(arr.slice(i, i + size));
    return chunks;
  };

  const categoryChunks = chunkArray(categories, 7);
  const brandChunks = chunkArray(brands, 7);

  const goProducts = (q: Record<string, string>) => {
    window.dispatchEvent(new Event("latn:resetFilters"));

    setTimeout(() => {
      const usp = new URLSearchParams();
      Object.entries(q).forEach(([k, v]) => usp.set(k, v));
      nav(`/products?${usp.toString()}`);
    }, 150);
  };

  // ========================================================================
  // 📱 MOBILE MODE — ACCORDION + AUTO CLOSE DRAWER
  // ========================================================================

  if (mobile) {
    const handleMobileClick = (q: Record<string, string>) => {
      closeDrawer && closeDrawer();
      goProducts(q);
    };

    return (
      <Box sx={{ width: "100%", px: 1 }}>
        {/* DANH MỤC */}
        <Accordion disableGutters elevation={0}>
          <AccordionSummary expandIcon={<ExpandMoreIcon />}>
            <Typography sx={{ fontWeight: 700, fontSize: 16 }}>Danh mục</Typography>
          </AccordionSummary>
          <AccordionDetails>
            {categories.map((c) => (
              <Typography
                key={c.id}
                sx={{
                  py: 1,
                  px: 1,
                  cursor: "pointer",
                  fontSize: 15,
                  borderBottom: "1px solid #eee",
                  "&:hover": { color: "#FFD700" },
                }}
                onClick={() => handleMobileClick({ category: c.name })}
              >
                {c.name}
              </Typography>
            ))}
          </AccordionDetails>
        </Accordion>

        {/* THƯƠNG HIỆU */}
        <Accordion disableGutters elevation={0}>
          <AccordionSummary expandIcon={<ExpandMoreIcon />}>
            <Typography sx={{ fontWeight: 700, fontSize: 16 }}>Thương hiệu</Typography>
          </AccordionSummary>
          <AccordionDetails>
            {brands.map((b) => (
              <Typography
                key={b.id}
                sx={{
                  py: 1,
                  px: 1,
                  cursor: "pointer",
                  fontSize: 15,
                  borderBottom: "1px solid #eee",
                  "&:hover": { color: "#FFD700" },
                }}
                onClick={() => handleMobileClick({ brand: b.name })}
              >
                {b.name}
              </Typography>
            ))}
          </AccordionDetails>
        </Accordion>
      </Box>
    );
  }

  // ========================================================================
  // 🖥 PC MODE — GRID 2 CỘT NHƯ CŨ
  // ========================================================================

  return (
    <Box
      sx={{
        display: "grid",
        gridTemplateColumns: "repeat(2, 1fr)",
        gap: 5,
        px: 6,
        py: 4,
        minWidth: "900px",
        maxWidth: "1200px",
        bgcolor: "#fff",
        color: "#111",
        borderRadius: 3,
        boxShadow: "0 10px 25px rgba(0,0,0,0.15)",
        animation: "fadeIn 0.25s ease",
      }}
    >
      {/* DANH MỤC */}
      <Box>
        <Typography
          variant="subtitle1"
          sx={{
            fontWeight: 800,
            mb: 1,
            textTransform: "uppercase",
            fontSize: 15,
          }}
        >
          Danh mục
        </Typography>
        <Divider sx={{ mb: 2 }} />

        <Grid container spacing={3}>
          {categoryChunks.map((chunk, colIndex) => (
            <Grid item xs key={colIndex}>
              {chunk.map((c) => (
                <Typography
                  key={c.id}
                  onClick={() => goProducts({ category: c.name })}
                  sx={{
                    fontSize: 14,
                    py: 0.5,
                    cursor: "pointer",
                    "&:hover": { color: "#FFD700" },
                  }}
                >
                  {c.name}
                </Typography>
              ))}
            </Grid>
          ))}
        </Grid>
      </Box>

      {/* THƯƠNG HIỆU */}
      <Box>
        <Typography
          variant="subtitle1"
          sx={{
            fontWeight: 800,
            mb: 1,
            textTransform: "uppercase",
            fontSize: 15,
          }}
        >
          Thương hiệu
        </Typography>
        <Divider sx={{ mb: 2 }} />

        <Grid container spacing={3}>
          {brandChunks.map((chunk, colIndex) => (
            <Grid item xs key={colIndex}>
              {chunk.map((b) => (
                <Typography
                  key={b.id}
                  onClick={() => goProducts({ brand: b.name })}
                  sx={{
                    fontSize: 14,
                    py: 0.5,
                    cursor: "pointer",
                    "&:hover": { color: "#FFD700" },
                  }}
                >
                  {b.name}
                </Typography>
              ))}
            </Grid>
          ))}
        </Grid>
      </Box>
    </Box>
  );
}

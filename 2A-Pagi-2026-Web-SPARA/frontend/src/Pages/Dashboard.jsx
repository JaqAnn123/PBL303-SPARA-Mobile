import React from "react";
import Sidebar from "../Components/Sidebar";
import DashboardPeminjam from "../Components/DashboardPeminjam";
import DashboardAdmin from "../Components/DashboardAdmin";
import { useStateContext } from "../Contexts/context";
import { Navigate } from "react-router-dom";

const Dashboard = () => {
  const { currentUser, userToken } = useStateContext();

  if (!userToken) {
    return <Navigate to="/login" />;
  }

  const backendRole = currentUser?.role?.toLowerCase() || "";
  const role = backendRole === "head" ? "kepala" : backendRole;
  const isManagementDashboard = role === "admin" || role === "kepala";
  const isPic = role === "pic";

  return (
    <div
      className={`min-h-screen ${
        isManagementDashboard
          ? "bg-[#FBF7EE]"
          : isPic
            ? "bg-[#f3f8f6]"
            : "bg-gradient-to-b from-[#FFF6F1] to-[#FFD1D1]"
      }`}
    >
      <Sidebar tealTheme={isManagementDashboard || isPic} />
      <div className="min-w-[300px] min-h-screen flex flex-col px-3">
        <div className="md:p-[50px] p-4 lg:ml-[300px]">
          {role === "admin" || role === "kepala" ? (
            <DashboardAdmin isHead={role === "kepala"} />
          ) : (
            <DashboardPeminjam isPic={isPic} />
          )}
        </div>
      </div>
    </div>
  );
};

export default Dashboard;

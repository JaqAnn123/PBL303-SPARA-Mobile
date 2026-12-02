import React from 'react';
import { Outlet } from 'react-router-dom';
import { useStateContext } from '../Contexts/context';
import axiosClient from '../axios';
import { useEffect } from 'react';
import { Navigate } from 'react-router-dom';
import Toast from '../Components/Toast';
import Cookies from "js-cookie";
import "./ManagementTheme.css";

const DefaultLayout = () => {
    const { setToken, userToken, setCurrentUser, userToe, setLoading, currentUser } = useStateContext();
    const role = currentUser?.role?.toLowerCase();
    const isManagementTheme = role === "admin" || role === "head" || role === "kepala";
   
    if (!userToken) {
        return <Navigate to="/login" />
    }
    useEffect(() => {
        const savedUser = Cookies.get("currentUser");
       
       

        axiosClient.get('/me')
           .then(({ data }) => {
               setCurrentUser(data.user);
           })
           .catch((error) => {
               console.log(error.response);
               setToken(null);
           })
           .finally(() => {
               setLoading(false);
           });
    }, []);

    return (
        <div className={isManagementTheme ? "spara-management-theme" : undefined}>
            <Toast />
            <Outlet />
        </div>
    );
}

export default DefaultLayout;
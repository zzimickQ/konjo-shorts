import express from "express";

const port = process.env.PORT || 3000;

async function main() {
    const app = express();
    
    app.use(express.json());


    app.listen(port, () => {
        console.log(`Server is running on port ${port}...`);
    });
}



main().then(() => {
    console.log(`Server started successfully.`);
}).catch((error) => {
    console.error("Error starting the server:", error);
    process.exit(1);
});